package com.k12.platform.agent.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.k12.platform.agent.client.AgentRuntimeClient;
import com.k12.platform.agent.mapper.AgentCoursewareMapper;
import com.k12.platform.agent.model.AgentCourseware;
import com.k12.platform.common.api.ApiResponse;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.test.context.junit.jupiter.SpringJUnitConfig;

import java.util.Arrays;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

/** 验证教师使用 AI 课件时的生成、发布权限边界。 */
@SpringJUnitConfig(CoursewareMethodSecurityTest.Config.class)
class CoursewareMethodSecurityTest {

    @Configuration
    @EnableMethodSecurity
    @Import(CoursewareService.class)
    static class Config {
    }

    @MockBean
    private AgentRuntimeClient runtimeClient;
    @MockBean
    private AgentCoursewareMapper coursewareMapper;

    @Autowired
    private CoursewareService service;

    @AfterEach
    void clearIdentity() {
        SecurityContextHolder.clearContext();
    }

    @Test
    @DisplayName("只有读取权限不能生成课件")
    void readOnlyUserCannotGenerateCourseware() {
        authenticate("agent:read");

        assertThatThrownBy(() -> service.generate("认识人工智能", "lower_primary", 6, null))
                .isInstanceOf(AccessDeniedException.class);
        verifyNoInteractions(runtimeClient, coursewareMapper);
    }

    @Test
    @DisplayName("智能体调用权限可以生成课件")
    void invokerCanGenerateCourseware() throws Exception {
        authenticate("agent:invoke");
        JsonNode document = new ObjectMapper().readTree("""
                {"title":"认识人工智能","slides":[{"title":"第一页"}]}
                """);
        when(runtimeClient.generateCourseware(any())).thenReturn(ApiResponse.ok(document));

        AgentCourseware result = service.generate("认识人工智能", "lower_primary", 6, null);

        assertThat(result.getStatus()).isEqualTo(AgentCourseware.STATUS_DRAFT);
        assertThat(result.getTitle()).isEqualTo("认识人工智能");
        verify(coursewareMapper).insert(any(AgentCourseware.class));
    }

    @Test
    @DisplayName("课程更新权限可以发布或下架课件")
    void courseUpdaterCanPublishCourseware() {
        authenticate("course:update");
        AgentCourseware entity = new AgentCourseware();
        entity.setCoursewareId("cw-1");
        entity.setStatus(AgentCourseware.STATUS_DRAFT);
        when(coursewareMapper.selectOne(any())).thenReturn(entity);

        AgentCourseware result = service.publish("cw-1", true);

        assertThat(result.getStatus()).isEqualTo(AgentCourseware.STATUS_PUBLISHED);
        assertThat(result.getPublishTime()).isNotNull();
        verify(coursewareMapper).updateById(entity);
    }

    private void authenticate(String... authorities) {
        Jwt jwt = Jwt.withTokenValue("test")
                .header("alg", "none")
                .subject("teacher")
                .claim("userId", "6")
                .build();
        SecurityContextHolder.getContext().setAuthentication(new JwtAuthenticationToken(
                jwt,
                Arrays.stream(authorities).map(SimpleGrantedAuthority::new).toList()
        ));
    }
}
