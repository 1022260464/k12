import { lazy, Suspense, useEffect, useMemo, useState } from "react";
import { X } from "lucide-react";
import { getStoredSession, login, logout, register } from "./api/auth.js";
import { FloatingAssistant } from "./components/FloatingAssistant.jsx";
import { ProfileSettingsModal } from "./components/ProfileSettingsModal.jsx";
import { SiteHeader } from "./components/SiteHeader.jsx";
import { AiStudioPage } from "./pages/AiStudioPage.jsx";
import { CodeLabPage } from "./pages/CodeLabPage.jsx";
import { CatRecognitionLessonPage } from "./pages/CatRecognitionLessonPage.jsx";
import { ChallengePage } from "./pages/ChallengePage.jsx";
import { ChallengeParkPage } from "./pages/ChallengeParkPage.jsx";
import { CourseDetailPage } from "./pages/CourseDetailPage.jsx";
import { CoursesPage } from "./pages/CoursesPage.jsx";
import { CoursewaresPage } from "./pages/CoursewaresPage.jsx";
import { DiagnosticPage } from "./pages/DiagnosticPage.jsx";
import { FindCatLessonPage } from "./pages/FindCatLessonPage.jsx";
import { HomePage } from "./pages/HomePage.jsx";
import { LeaderboardPage } from "./pages/LeaderboardPage.jsx";
import { ProgressPage } from "./pages/ProgressPage.jsx";
import { PictureBooksPage } from "./pages/PictureBooksPage.jsx";
import { PictureBookReaderPage } from "./pages/PictureBookReaderPage.jsx";
import { StudentHomeworkPage } from "./pages/StudentHomeworkPage.jsx";
import { TasksPage } from "./pages/TasksPage.jsx";
import { AUTH_STORAGE_KEY, profileApi } from "./api/client.js";
import {
  EXPERIENCE,
  experienceNavigation,
  experienceForSchoolStage,
  readStoredExperience,
  storeExperience,
} from "./experience/experience.js";
import { visualsFor } from "./experience/visualAssets.js";
import { topicIdForKnowledgeCode } from "./data/teachingTopics.js";
import {
  PASSWORD_RULES_TEXT,
  USERNAME_RULES_TEXT,
  mapUniqueIdentityError,
  passwordStrength,
  validateRegisterForm,
} from "./utils/passwordValidation.js";

const listPages = new Set([
  "home",
  "ai-studio",
  "picture-books",
  "courses",
  "tasks",
  "challenge",
  "challenge-park",
  "visual-code-lab",
  "code-lab",
  "leaderboard",
  "progress",
  "cat-lesson",
  "find-cat-lesson",
  "coursewares",
  "diagnostic",
]);
// 通用页：不属于某一体验的导航，但两种体验下都允许直达/刷新（否则带档案用户一刷新就被弹回首页）。
const universalPages = new Set(["cat-lesson", "find-cat-lesson", "diagnostic"]);
function pagesAllowedFor(experience) {
  return new Set([
    ...(experienceNavigation[experience] || []).map(([id]) => id),
    ...universalPages,
  ]);
}
const VisualCodeLabPage = lazy(() => import("./pages/VisualCodeLabPage.jsx")
  .then((module) => ({ default: module.VisualCodeLabPage })));

function parseRoute() {
  const raw = window.location.hash.replace(/^#\/?/, "") || "home";
  const parts = raw.split("/").filter(Boolean);
  const root = parts[0] || "home";

  if (root === "courses" && parts[1]) {
    const chapterId = parts[2] === "chapters" && parts[3] ? parts[3] : null;
    return {
      page: "course-detail",
      nav: "courses",
      courseId: parts[1],
      chapterId,
    };
  }
  if (root === "picture-books" && parts[1]) {
    return { page: "picture-book-reader", nav: "picture-books", bookCode: parts[1] };
  }
  if (root === "tasks" && parts[1]) {
    return {
      page: "task-detail",
      nav: "tasks",
      homeworkId: parts[1],
    };
  }
  if (root === "profile") {
    return { page: "home", nav: "home", courseId: null, chapterId: null, homeworkId: null, openProfile: true };
  }
  if (root === "challenge-park") {
    return { page: "challenge-park", nav: "challenge", courseId: null, chapterId: null, homeworkId: null };
  }
  if (listPages.has(root)) {
    // nav 即页面 id：学段闸门（pagesAllowedFor）负责把不允许的页面弹回首页
    // （小学无编程实验、初高中无积木实验室）
    return { page: root, nav: root, courseId: null, chapterId: null, homeworkId: null };
  }
  return { page: "home", nav: "home", courseId: null, chapterId: null, homeworkId: null };
}

function AuthDialog({ initialMode = "login", onClose, onSuccess }) {
  const [mode, setMode] = useState(initialMode);
  const [form, setForm] = useState({ username: "", password: "", nickname: "", email: "" });
  const [error, setError] = useState("");
  const [fieldErrors, setFieldErrors] = useState({ username: "", email: "" });
  const [submitting, setSubmitting] = useState(false);

  function updateField(field, value) {
    setForm((current) => ({ ...current, [field]: value }));
    if (fieldErrors[field]) {
      setFieldErrors((current) => ({ ...current, [field]: "" }));
    }
    if (error) setError("");
  }

  async function handleSubmit(event) {
    event.preventDefault();
    setSubmitting(true);
    setError("");
    setFieldErrors({ username: "", email: "" });
    try {
      if (mode === "register") {
        const validationError = validateRegisterForm(form);
        if (validationError) {
          if (validationError.includes("用户名") || validationError.includes("账号")) {
            setFieldErrors({ username: validationError, email: "" });
          } else if (validationError.includes("邮箱")) {
            setFieldErrors({ username: "", email: validationError });
          } else {
            setError(validationError);
          }
          setSubmitting(false);
          return;
        }
        await register({
          username: form.username.trim(),
          password: form.password,
          nickname: form.nickname.trim(),
          email: form.email.trim() || null,
        });
      }
      onSuccess(await login(form.username.trim(), form.password));
    } catch (authError) {
      if (mode === "register") {
        const mapped = mapUniqueIdentityError(authError.message);
        setFieldErrors(mapped.fields);
        setError(mapped.form);
      } else {
        setError(authError.message);
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="dialog-backdrop" role="presentation" onMouseDown={onClose}>
      <section className="login-dialog" role="dialog" aria-modal="true" aria-labelledby="login-title" onMouseDown={(event) => event.stopPropagation()}>
        <button className="icon-button dialog-close" type="button" title="关闭" onClick={onClose}><X size={19} /></button>
        <div className="dialog-brand"><span className="brand-mark"><img src="/assets/brand-face-doodle.png" alt="" /></span></div>
        <p className="eyebrow">{mode === "login" ? "欢迎回来" : "创建学习账号"}</p>
        <h2 id="login-title">{mode === "login" ? "登录学习空间" : "注册学生账号"}</h2>
        <p className="dialog-note">
          {mode === "login"
            ? "登录后同步课程、作业和学习记录。"
            : `${USERNAME_RULES_TEXT}；${PASSWORD_RULES_TEXT}。`}
        </p>
        <form onSubmit={handleSubmit}>
          <label>
            用户名
            <input
              autoFocus
              value={form.username}
              minLength={mode === "register" ? 4 : undefined}
              maxLength={32}
              pattern={mode === "register" ? "[A-Za-z][A-Za-z0-9_]{3,31}" : undefined}
              title={USERNAME_RULES_TEXT}
              aria-invalid={Boolean(fieldErrors.username)}
              onChange={(event) => updateField("username", event.target.value)}
              placeholder={mode === "register" ? "例如：student01" : "请输入用户名"}
              required
            />
            {fieldErrors.username && <small className="field-error" role="alert">{fieldErrors.username}</small>}
          </label>
          {mode === "register" && (
            <label>
              姓名或昵称
              <input
                value={form.nickname}
                maxLength={64}
                onChange={(event) => updateField("nickname", event.target.value)}
                placeholder="例如：小明"
                required
              />
            </label>
          )}
          {mode === "register" && (
            <label>
              邮箱（选填）
              <input
                type="email"
                value={form.email}
                maxLength={128}
                aria-invalid={Boolean(fieldErrors.email)}
                onChange={(event) => updateField("email", event.target.value)}
                placeholder="name@example.com"
              />
              {fieldErrors.email && <small className="field-error" role="alert">{fieldErrors.email}</small>}
            </label>
          )}
          <label>
            密码
            <input
              type="password"
              value={form.password}
              minLength={mode === "register" ? 8 : undefined}
              maxLength={72}
              autoComplete={mode === "register" ? "new-password" : "current-password"}
              onChange={(event) => updateField("password", event.target.value)}
              placeholder={mode === "register" ? "至少8位，含字母和数字" : "请输入密码"}
              required
            />
          </label>
          {mode === "register" && (
            <ul className="password-checklist auth-checklist" aria-label="注册要求">
              <li className={/^[a-zA-Z][a-zA-Z0-9_]{3,31}$/.test(form.username.trim()) ? "ok" : ""}>账号合法</li>
              <li className={passwordStrength(form.password).lengthOk ? "ok" : ""}>密码 8–72 位</li>
              <li className={passwordStrength(form.password).hasLetter ? "ok" : ""}>含字母</li>
              <li className={passwordStrength(form.password).hasDigit ? "ok" : ""}>含数字</li>
            </ul>
          )}
          {error && <p className="form-error" role="alert">{error}</p>}
          <button className="button primary full" type="submit" disabled={submitting}>
            {submitting ? "正在提交..." : mode === "login" ? "登录" : "注册并登录"}
          </button>
        </form>
        <button
          className="account-switch"
          type="button"
          onClick={() => {
            setMode(mode === "login" ? "register" : "login");
            setError("");
            setFieldErrors({ username: "", email: "" });
          }}
        >
          {mode === "login" ? "没有账号？注册学生账号" : "已有账号？返回登录"}
        </button>
      </section>
    </div>
  );
}

export function App() {
  const [session, setSession] = useState(getStoredSession);
  const [route, setRoute] = useState(parseRoute);
  const [assistantDraft, setAssistantDraft] = useState(null);
  const [practiceRevision, setPracticeRevision] = useState(0);
  const [showLogin, setShowLogin] = useState(false);
  const [authMode, setAuthMode] = useState("login");
  const [showProfile, setShowProfile] = useState(false);
  const [profile, setProfile] = useState(null);
  const [learningProfile, setLearningProfile] = useState(null);
  const [experience, setExperience] = useState(() => readStoredExperience() || EXPERIENCE.TEEN);
  const displayName = useMemo(
    () => profile?.nickname || session?.user?.username || "同学",
    [profile, session],
  );
  const experienceVisuals = visualsFor(experience);
  const footerMascot = experienceVisuals.mascot;
  const experienceArtStyle = {
    "--experience-mascot-art": `url("${experienceVisuals.mascot}")`,
    "--experience-reading-art": `url("${experienceVisuals.reading}")`,
    "--experience-courses-art": `url("${experienceVisuals.courses}")`,
    "--experience-progress-art": `url("${experienceVisuals.progress}")`,
    "--experience-encouragement-art": `url("${experienceVisuals.encouragement}")`,
  };

  useEffect(() => {
    const handleHashChange = () => setRoute(parseRoute());
    window.addEventListener("hashchange", handleHashChange);
    return () => window.removeEventListener("hashchange", handleHashChange);
  }, []);

  useEffect(() => {
    if (!route.openProfile) return;
    if (session) setShowProfile(true);
    else {
      setAuthMode("login");
      setShowLogin(true);
    }
    if (window.location.hash === "#profile" || window.location.hash === "#/profile") {
      window.location.hash = "#home";
    }
  }, [route.openProfile, session]);

  // 新标签页与当前页共用 localStorage 令牌；其它标签登录/退出时同步 UI
  useEffect(() => {
    const onStorage = (event) => {
      if (event.key !== AUTH_STORAGE_KEY) return;
      setSession(getStoredSession());
    };
    window.addEventListener("storage", onStorage);
    return () => window.removeEventListener("storage", onStorage);
  }, []);

  useEffect(() => {
    if (!session) {
      setProfile(null);
      setLearningProfile(null);
      setShowProfile(false);
      return undefined;
    }
    let alive = true;
    Promise.all([
      profileApi.me(),
      profileApi.getLearningProfile().catch(() => null),
    ])
      .then(([account, learning]) => {
        if (!alive) return;
        setProfile(account);
        setLearningProfile(learning);
        if (learning?.schoolStage) {
          const profileExperience = experienceForSchoolStage(learning.schoolStage);
          storeExperience(profileExperience);
          setExperience(profileExperience);
          if (!pagesAllowedFor(profileExperience).has(route.nav)) navigate("home");
        }
      })
      .catch(() => {
        if (!alive) return;
        setProfile(null);
        setLearningProfile(null);
      });
    return () => { alive = false; };
  }, [session]);

  function changeExperience(nextExperience) {
    if (!Object.values(EXPERIENCE).includes(nextExperience)) return;
    storeExperience(nextExperience);
    setExperience(nextExperience);
    if (!pagesAllowedFor(nextExperience).has(route.nav)) navigate("home");
  }

  // 学段导航闸门：直链/刷新到本学段没有的页面时回首页
  // （小学无「编程实验」，初高中无积木「图形编程」）
  useEffect(() => {
    if (!pagesAllowedFor(experience).has(route.nav)) navigate("home");
  }, [experience, route.nav]);

  function navigate(nextPage) {
    window.location.hash = `#${nextPage}`;
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  function openAuth(mode) {
    setAuthMode(mode);
    setShowLogin(true);
  }

  function openProfile() {
    if (!session) {
      openAuth("login");
      return;
    }
    setShowProfile(true);
  }

  function requireLogin(action) {
    if (session) action?.();
    else openAuth("login");
  }

  let content = null;
  if (route.page === "course-detail") {
    content = (
      <CourseDetailPage
        session={session}
        requireLogin={requireLogin}
        navigate={navigate}
        courseId={route.courseId}
        chapterId={route.chapterId}
        onLaunchActivity={(activity, launch) => {
          if (!launch) return;
          if (launch.draftRequest) setAssistantDraft(launch.draftRequest);
          if (launch.exampleId) sessionStorage.setItem("k12-codelab-example", launch.exampleId);
          navigate(launch.route);
        }}
      />
    );
  } else if (route.page === "picture-book-reader") {
    content = <PictureBookReaderPage bookCode={route.bookCode} navigate={navigate} />;
  } else if (route.page === "task-detail") {
    content = (
      <StudentHomeworkPage
        session={session}
        requireLogin={requireLogin}
        navigate={navigate}
        homeworkId={route.homeworkId}
        experience={experience}
      />
    );
  } else {
    const pages = {
      home: <HomePage
        session={session}
        displayName={displayName}
        navigate={navigate}
        requireLogin={requireLogin}
        onAskTopic={(topic) => {
          const gapText = topic?.gaps?.length
            ? `。请先说明我缺少的先修知识「${topic.gaps.map((item) => item.title || item.code).join("、")}」，再带我分步练习`
            : "，并给我一个适合当前学段的分步练习";
          setAssistantDraft({
            prompt: `请带我学习「${topic?.title || topic?.code || "推荐知识点"}」${gapText}。`,
            topicId: topicIdForKnowledgeCode(topic?.code),
            preferDeterministic: false,
          });
          requireLogin(() => navigate("ai-studio"));
        }}
        experience={experience}
        schoolStage={learningProfile?.schoolStage}
      />,
      "picture-books": (
        <PictureBooksPage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          experience={experience}
          learningProfile={learningProfile}
        />
      ),
      "cat-lesson": (
        <CatRecognitionLessonPage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          onAskTopic={(topic) => {
            setAssistantDraft({
              prompt: `请带我学习「${topic?.title || "图像分类"}」，并给我一个适合当前学段的分步练习。`,
              topicId: topicIdForKnowledgeCode(topic?.code),
              preferDeterministic: false,
            });
            requireLogin(() => navigate("ai-studio"));
          }}
          onContinue={(nextTopic) => {
            setAssistantDraft({
              prompt: `我刚完成了“AI 为什么能认出小猫”。请继续讲解「${nextTopic?.title || "图像中的物体"}」，先说明为什么推荐它，再给我一个适合小学低年级的小任务。`,
              topicId: topicIdForKnowledgeCode(nextTopic?.code) || "image-classification",
              preferDeterministic: true,
            });
            navigate("ai-studio");
          }}
        />
      ),
      "find-cat-lesson": (
        <FindCatLessonPage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          onContinue={(nextTopic) => {
            setAssistantDraft({
              prompt: `我刚完成第二课“找到小猫在哪里”，学会了 AI 会用方框指出物体在哪里。请继续讲解「${nextTopic?.title || "目标检测"}」，先说明为什么推荐它，再给我一个适合小学低年级的小任务。`,
              topicId: topicIdForKnowledgeCode(nextTopic?.code) || "computer-vision-object-detection",
              preferDeterministic: true,
            });
            navigate("ai-studio");
          }}
        />
      ),
      "ai-studio": (
        <AiStudioPage
          session={session}
          displayName={displayName}
          requireLogin={requireLogin}
          navigate={navigate}
          draftRequest={assistantDraft}
          onDraftConsumed={() => setAssistantDraft(null)}
          onPracticeRecorded={() => setPracticeRevision((value) => value + 1)}
          experience={experience}
          schoolStage={learningProfile?.schoolStage}
        />
      ),
      coursewares: (
        <CoursewaresPage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          experience={experience}
          learningProfile={learningProfile}
        />
      ),
      courses: <CoursesPage session={session} requireLogin={requireLogin} navigate={navigate} experience={experience} learningProfile={learningProfile}
        onAskKnowledgePoint={(point) => {
          setAssistantDraft({
            prompt: `请讲解知识点「${point.title}」，用适合我学段的例子说明，并给我一道小练习。`,
            topicCode: point.code,
            preferDeterministic: true,
          });
          requireLogin(() => navigate("ai-studio"));
        }} />,
      tasks: <TasksPage session={session} requireLogin={requireLogin} navigate={navigate} experience={experience} />,
      challenge: (
        <ChallengePage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          experience={experience}
          schoolStage={learningProfile?.schoolStage}
        />
      ),
      "challenge-park": <ChallengeParkPage session={session} navigate={navigate} experience={experience} />,
      "visual-code-lab": (
        <Suspense fallback={<div className="page page-loading">正在准备图形化实验...</div>}>
          <VisualCodeLabPage session={session} requireLogin={requireLogin} navigate={navigate} experience={experience} />
        </Suspense>
      ),
      "code-lab": <CodeLabPage session={session} requireLogin={requireLogin} experience={experience} />,
      leaderboard: <LeaderboardPage session={session} requireLogin={requireLogin} experience={experience} />,
      diagnostic: (
        <DiagnosticPage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          experience={experience}
          schoolStage={learningProfile?.schoolStage}
        />
      ),
      progress: (
        <ProgressPage
          session={session}
          requireLogin={requireLogin}
          navigate={navigate}
          onOpenProfile={openProfile}
          onPractice={(topic) => {
            setAssistantDraft({ topic });
            requireLogin(() => navigate("ai-studio"));
          }}
          practiceRevision={practiceRevision}
          experience={experience}
          activeLearningProfile={learningProfile}
        />
      ),
    };
    content = pages[route.page];
  }

  return (
    <main
      className={`student-experience experience-${experience}`}
      data-experience={experience}
      style={experienceArtStyle}
    >
      <SiteHeader
        page={route.nav}
        session={session}
        displayName={displayName}
        avatarUrl={profile?.avatarUrl}
        navigate={navigate}
        requireLogin={requireLogin}
        onAskKnowledge={(point) => {
          const title = point?.title || point?.code || "该知识点";
          setAssistantDraft({
            prompt: `请讲解知识点「${title}」${point?.code ? `（${point.code}）` : ""}，用适合我学段的例子说明，并给我一道小练习。`,
            preferDeterministic: false,
          });
          requireLogin(() => navigate("ai-studio"));
        }}
        onOpenProfile={openProfile}
        onLogin={() => openAuth("login")}
        onRegister={() => openAuth("register")}
        onLogout={() => { logout(); setAssistantDraft(null); setProfile(null); setLearningProfile(null); setShowProfile(false); setSession(null); }}
        experience={experience}
        learningProfile={learningProfile}
        onExperienceChange={changeExperience}
      />
      <div className="route-view" key={`${experience}:${route.page}`}>{content}</div>
      <footer className="site-footer">
        <button className="brand brand-button" type="button" onClick={() => navigate("home")}>
          <span className="brand-mark"><img src={footerMascot} alt="" /></span><span>EduGraph AI</span>
        </button>
        <p>{experience === EXPERIENCE.PRIMARY ? "陪伴小学生探索人工智能" : "面向初高中阶段的人工智能学习平台"}</p>
        <span>© 2026 K12 Platform</span>
      </footer>
      <FloatingAssistant page={route.page} session={session} navigate={navigate} onRequireLogin={() => openAuth("login")} experience={experience} />
      {showLogin && (
        <AuthDialog
          initialMode={authMode}
          onClose={() => setShowLogin(false)}
          onSuccess={(nextSession) => { setSession(nextSession); setShowLogin(false); }}
        />
      )}
      {showProfile && session && (
        <ProfileSettingsModal
          session={session}
          onClose={() => setShowProfile(false)}
          onProfileUpdated={(data) => setProfile(data)}
          onLearningProfileUpdated={(data) => {
            setLearningProfile(data);
            if (data?.schoolStage) changeExperience(experienceForSchoolStage(data.schoolStage));
          }}
        />
      )}
    </main>
  );
}
