package com.k12.platform.gateway.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.k12.platform.common.security.K12Authorities;
import com.k12.platform.common.security.K12JwtClaimsValidator;
import com.k12.platform.common.security.K12JwtConfigurationValidator;
import com.k12.platform.common.security.K12JwtProperties;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.convert.converter.Converter;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.authorization.AuthorizationDecision;
import org.springframework.security.authorization.ReactiveAuthorizationManager;
import org.springframework.security.web.server.authorization.AuthorizationContext;
import org.springframework.security.config.annotation.web.reactive.EnableWebFluxSecurity;
import org.springframework.security.config.web.server.ServerHttpSecurity;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.NimbusReactiveJwtDecoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.ReactiveJwtDecoder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
import org.springframework.security.oauth2.server.resource.authentication.ReactiveJwtAuthenticationConverterAdapter;
import org.springframework.security.web.server.SecurityWebFilterChain;
import org.springframework.security.web.server.ServerAuthenticationEntryPoint;
import org.springframework.security.web.server.context.NoOpServerSecurityContextRepository;
import reactor.core.publisher.Mono;

/*
 * Gateway 使用 WebFlux 安全链统一验证 JWT。
 *
 * Spring Cloud Gateway 基于 Reactor/WebFlux，因此这里使用 ServerHttpSecurity，
 * 不能复用 Servlet 项目中的 HttpSecurity。两套 API 写法不同，但安全目标相同：
 * 登录和注册匿名放行，其余业务请求必须携带有效 Bearer Token。
 */
@Configuration
@EnableWebFluxSecurity
@EnableConfigurationProperties(K12JwtProperties.class)
public class SecurityConfig {

    private static final Logger log = LoggerFactory.getLogger(SecurityConfig.class);

    @Bean
    public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http, ObjectMapper objectMapper) {
        // 学习行为不是课程管理：学生必须同时拥有角色和读取权限，管理员可访问。
        ReactiveAuthorizationManager<AuthorizationContext> studyAccess = (authentication, context) -> authentication
                .map(auth -> {
                    var authorities = auth.getAuthorities().stream().map(value -> value.getAuthority()).toList();
                    return new AuthorizationDecision(auth.isAuthenticated() && (authorities.contains("ROLE_ADMIN")
                            || (authorities.contains("ROLE_STUDENT") && authorities.contains("course:read"))));
                }).defaultIfEmpty(new AuthorizationDecision(false));
        /*
         * AuthenticationEntryPoint 专门处理“认证失败”：无 Token、Token 过期、签名错误等。
         * 它返回 401；有合法 Token 但权限不足由 AccessDeniedHandler 返回 403。
         */
        ServerAuthenticationEntryPoint authenticationEntryPoint = (exchange, exception) -> {
            log.info(
                    "Gateway authentication rejected, method={}, path={}, reason={}",
                    exchange.getRequest().getMethod(),
                    exchange.getRequest().getPath().value(),
                    exception.getMessage()
            );
            return GatewaySecurityErrorWriter.write(
                    exchange,
                    objectMapper,
                    HttpStatus.UNAUTHORIZED,
                    "未登录、登录已过期或令牌无效"
            );
        };
        /* 每个链式方法都在配置同一条 WebFlux 安全过滤链，最后 build() 才创建对象。 */
        return http
                /* JWT 放在 Authorization 请求头，不依赖 Cookie，所以当前纯 API 模式关闭 CSRF。 */
                .csrf(ServerHttpSecurity.CsrfSpec::disable)
                /* 不使用 Spring 自动生成的网页表单登录，也不继续使用 HTTP Basic。 */
                .formLogin(ServerHttpSecurity.FormLoginSpec::disable)
                .httpBasic(ServerHttpSecurity.HttpBasicSpec::disable)
                /* Bearer Token 每次独立验证，不把登录状态保存在 WebSession。 */
                .securityContextRepository(NoOpServerSecurityContextRepository.getInstance())
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .accessDeniedHandler((exchange, exception) -> {
                            log.info(
                                    "Gateway access denied, method={}, path={}, reason={}",
                                    exchange.getRequest().getMethod(),
                                    exchange.getRequest().getPath().value(),
                                    exception.getMessage()
                            );
                            return GatewaySecurityErrorWriter.write(
                                    exchange,
                                    objectMapper,
                                    HttpStatus.FORBIDDEN,
                                    "没有访问该资源的权限"
                            );
                        })
                )
                .authorizeExchange(exchanges -> exchanges
                        /* permitAll 仅允许请求进入登录/健康接口，不代表自动认证成功。 */
                        .pathMatchers(
                                "/actuator/health",
                                "/actuator/info",
                                "/api/v1/gateway/health",
                                "/api/v1/iam/health",
                                "/api/v1/learning/health",
                                "/api/v1/agents/health",
                                "/api/v1/assessments/health",
                                "/api/v1/iam/auth/login",
                                "/api/v1/iam/auth/register"
                        ).permitAll()
                        /*
                         * hasAnyAuthority(A, B) 表示当前令牌拥有 A 或 B 任意一个即可。
                         * ROLE_ADMIN 是管理员兜底；user:read 是可单独分配的细粒度权限。
                         */
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/users/me/learning-profile").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.LEARNING_PROFILE_READ)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/iam/users/me/learning-profile").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.LEARNING_PROFILE_UPDATE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/users/me/behavior").authenticated()
                        .pathMatchers(HttpMethod.POST, "/api/v1/iam/users/me/behavior/off-topic").authenticated()
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/users/me").authenticated()
                        .pathMatchers(HttpMethod.PUT, "/api/v1/iam/users/me").authenticated()
                        .pathMatchers(HttpMethod.POST, "/api/v1/iam/users/me/avatar").authenticated()
                        .pathMatchers(HttpMethod.PUT, "/api/v1/iam/users/me/password").authenticated()
                        .pathMatchers(HttpMethod.PUT, "/api/v1/iam/users/*/password", "/api/v1/iam/users/*/status").hasAuthority(K12Authorities.ROLE_ADMIN)
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/audits/**").hasAuthority(K12Authorities.ROLE_ADMIN)
                        .pathMatchers(HttpMethod.POST, "/api/v1/iam/users/students/validate").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/users/students").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/users/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.USER_READ)
                        .pathMatchers(HttpMethod.POST, "/api/v1/iam/users/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.USER_CREATE)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/iam/users/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.USER_UPDATE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/iam/users/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.USER_DELETE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/iam/roles/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.ROLE_READ)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/iam/roles/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.ROLE_UPDATE)
                        // 具体动作必须先匹配，否则报名/进度 PUT 会误命中 course:update。
                        .pathMatchers(HttpMethod.GET, "/api/v1/learning/courses/*/enrollment", "/api/v1/learning/courses/*/progress").access(studyAccess)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/learning/courses/*/enrollment", "/api/v1/learning/courses/*/chapters/*/progress").access(studyAccess)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/learning/courses/*/enrollment").access(studyAccess)
                        /* 图形化关卡管理必须先于通用 learning 规则；已发布列表允许游客试玩。 */
                        .pathMatchers("/api/v1/learning/visual-programming/admin/**").hasAuthority(K12Authorities.ROLE_ADMIN)
                        .pathMatchers(HttpMethod.GET, "/api/v1/learning/visual-programming/missions/published",
                                "/api/v1/learning/visual-programming/missions/published/**").permitAll()
                        .pathMatchers("/api/v1/learning/picture-books/admin/**").hasAuthority(K12Authorities.ROLE_ADMIN)
                        .pathMatchers(HttpMethod.GET, "/api/v1/learning/picture-books/published",
                                "/api/v1/learning/picture-books/published/**").permitAll()
                        .pathMatchers(HttpMethod.POST, "/api/v1/learning/teaching-resources/search-test")
                                .hasAuthority(K12Authorities.ROLE_ADMIN)
                        .pathMatchers(HttpMethod.POST, "/api/v1/learning/courses/personalized").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_READ)
                        .pathMatchers(HttpMethod.POST, "/api/v1/learning/courses/*/chapters", "/api/v1/learning/courses/*/chapters/*/sections",
                                "/api/v1/learning/courses/*/chapters/*/sections/*/activities").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_UPDATE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/learning/courses/*/publish", "/api/v1/learning/courses/*/cover", "/api/v1/learning/courses/*/content-images").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_UPDATE)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/learning/courses/*/chapters/*/sections/*",
                                "/api/v1/learning/courses/*/chapters/*/sections/*/activities/*").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_UPDATE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/learning/courses/*/chapters/*", "/api/v1/learning/courses/*/chapters/*/sections/*",
                                "/api/v1/learning/courses/*/chapters/*/sections/*/activities/*").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_UPDATE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/learning/courses/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_READ)
                        .pathMatchers(HttpMethod.POST, "/api/v1/learning/courses/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_CREATE)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/learning/courses/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_UPDATE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/learning/courses/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_DELETE)
                        /* 已发布课件是公开教学内容：未登录可浏览书架和打开课件；教师可生成、发布和管理。
                         * 必须放在下面的 GET /agents/** 通配规则之前（首次匹配生效）。 */
                        .pathMatchers(HttpMethod.GET, "/api/v1/agents/courseware/published",
                                "/api/v1/agents/courseware/published/**").permitAll()
                        .pathMatchers(HttpMethod.GET, "/api/v1/agents/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.AGENT_READ)
                        /* 课件生成属于智能体调用，发布/下架属于课程内容更新，必须先于通用 POST 规则。 */
                        .pathMatchers(HttpMethod.POST, "/api/v1/agents/courseware/generate")
                                .hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.AGENT_INVOKE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/agents/courseware/*/publish",
                                "/api/v1/agents/courseware/*/unpublish")
                                .hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.COURSE_UPDATE)
                        /* 运行、取消和重试都属于“调用智能体”，必须先于下面的 Agent 配置管理通配规则。 */
                        .pathMatchers(HttpMethod.POST,
                                "/api/v1/agents/*/runs",
                                "/api/v1/agents/code-executions",
                                "/api/v1/agents/speech/synthesize",
                                "/api/v1/agents/speech/recognize",
                                "/api/v1/agents/quiz/generate",
                                "/api/v1/agents/runs/*/cancel",
                                "/api/v1/agents/runs/*/retry"
                        ).hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.AGENT_INVOKE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/agents/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.AGENT_CREATE)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/agents/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.AGENT_UPDATE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/agents/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.AGENT_DELETE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/assessments/homeworks/*/submit").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_SUBMIT)
                        .pathMatchers(HttpMethod.POST, "/api/v1/assessments/homeworks/*/grade").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/assessments/homeworks/*/return").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/assessments/homeworks/*/submissions").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/assessments/homeworks/*/submissions/me/detail").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_READ)
                        .pathMatchers(HttpMethod.GET, "/api/v1/assessments/homeworks/*/submissions/*/detail").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/assessments/homeworks/*/submissions/*/answers/*/grade").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/assessments/homeworks/*/questions/*").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/assessments/homeworks/*/questions/*/attachments").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/assessments/homeworks/*/questions/*/attachments/*").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/assessments/homeworks/*/submissions/*/grade-history").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_GRADE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/assessments/homeworks/*/recipients").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.POST, "/api/v1/assessments/homeworks/*/publish", "/api/v1/assessments/homeworks/*/close").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.GET, "/api/v1/assessments/homeworks/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_READ)
                        .pathMatchers(HttpMethod.POST, "/api/v1/assessments/homeworks/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_CREATE)
                        .pathMatchers(HttpMethod.PUT, "/api/v1/assessments/homeworks/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_UPDATE)
                        .pathMatchers(HttpMethod.DELETE, "/api/v1/assessments/homeworks/**").hasAnyAuthority(K12Authorities.ROLE_ADMIN, K12Authorities.HOMEWORK_DELETE)
                        /* 没有单独声明的新接口默认也必须登录，避免新增接口意外匿名暴露。 */
                        .anyExchange().authenticated()
                )
                .oauth2ResourceServer(resourceServer -> resourceServer
                        /* 开启 Bearer Token 资源服务器能力：从 Authorization 请求头读取 JWT。 */
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .jwt(jwt -> jwt.jwtAuthenticationConverter(jwtAuthenticationConverter()))
                )
                .build();
    }

    @Bean
    public ReactiveJwtDecoder reactiveJwtDecoder(K12JwtProperties properties) {
        /*
         * Decoder 做两类工作：
         * 1. 用 HS256 密钥验证签名，证明 Token 未被篡改；
         * 2. 调用下面的 validators 校验时间、issuer 和业务 claims。
         */
        NimbusReactiveJwtDecoder decoder = NimbusReactiveJwtDecoder.withSecretKey(properties.secretKey()).build();
        /* createDefaultWithIssuer 同时包含标准时间校验和 iss 校验。 */
        OAuth2TokenValidator<Jwt> issuerValidator =
                JwtValidators.createDefaultWithIssuer(properties.getIssuer());
        /* Delegating 表示两个校验器必须全部成功。 */
        decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(
                issuerValidator,
                new K12JwtClaimsValidator()
        ));
        return decoder;
    }

    @Bean
    public K12JwtConfigurationValidator k12JwtConfigurationValidator(
            K12JwtProperties properties,
            Environment environment
    ) {
        return new K12JwtConfigurationValidator(properties, environment);
    }

    private Converter<Jwt, Mono<AbstractAuthenticationToken>> jwtAuthenticationConverter() {
        /*
         * 默认 Spring 会读取 scope/scp，并添加 SCOPE_ 前缀。
         * 本项目把权限放在 authorities claim，所以必须明确告诉转换器读取该字段。
         */
        JwtGrantedAuthoritiesConverter authoritiesConverter = new JwtGrantedAuthoritiesConverter();
        authoritiesConverter.setAuthoritiesClaimName("authorities");
        /* 保留数据库中的原值：ROLE_ADMIN、course:read，不额外添加 SCOPE_。 */
        authoritiesConverter.setAuthorityPrefix("");

        JwtAuthenticationConverter delegate = new JwtAuthenticationConverter();
        delegate.setJwtGrantedAuthoritiesConverter(authoritiesConverter);
        /* 普通转换器是同步 API，Adapter 把它适配成 WebFlux 需要的 Mono。 */
        return new ReactiveJwtAuthenticationConverterAdapter(delegate);
    }
}
