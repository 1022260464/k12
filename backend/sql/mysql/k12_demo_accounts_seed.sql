-- Canonical local demo accounts for the K12 platform.
-- Passwords are stored only as BCrypt hashes. This script is idempotent.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
SET collation_connection = 'utf8mb4_unicode_ci';

USE k12_auth;

INSERT INTO sys_user (
    username,
    password_hash,
    nickname,
    status,
    failed_login_count,
    off_topic_strike_count,
    abnormal_behavior_count,
    locked_until,
    last_login_time,
    deleted
) VALUES
    ('wskid01', '$2a$10$wPm/CoH4wZt5No8rZ2boGOV/rE9TDYHWMiwHwVeoQ4zf1sEdQG0CC', '小学低年级演示学生', 1, 0, 0, 0, NULL, NULL, 0),
    ('wsupper01', '$2a$10$atYXB44tebxaICd1ysPkmezbnL7igvIIgn.UvKq.p.LYmmVe67b6W', '小学高年级演示学生', 1, 0, 0, 0, NULL, NULL, 0),
    ('wsteen01', '$2a$10$QoJ6gishXmEhm4G.OgBeLehu7JZO0TJH3EcDokqBl63gfudoXuVNu', '初中演示学生', 1, 0, 0, 0, NULL, NULL, 0),
    ('e2esenior01', '$2a$10$4ZHBUROHByG9zjChBBTfzez2w4LWjOkNErZC7jIhBNnFmhPzyUelq', '高中演示学生', 1, 0, 0, 0, NULL, NULL, 0),
    ('student002', '$2a$10$N8i9QScYUNHO9SSmtzEosuHVGq2FDXTfo/eBM.khDbZtArSmvh5Sy', '个性化学习演示学生', 1, 0, 0, 0, NULL, NULL, 0),
    ('teacher01', '$2a$10$sV3U/SkpeWH4er2Pnv51J.M5.no4zMa8STO.ULemUx1a8ZIUcS1W6', '演示教师', 1, 0, 0, 0, NULL, NULL, 0),
    ('admin', '$2a$10$bPUnA3Z6YrDhDLuQ6DahV.x9aq1Xg3tA.eUKyBBK6a7KJ0bMcsFQa', '系统管理员', 1, 0, 0, 0, NULL, NULL, 0)
ON DUPLICATE KEY UPDATE
    password_hash = VALUES(password_hash),
    nickname = VALUES(nickname),
    status = 1,
    failed_login_count = 0,
    off_topic_strike_count = 0,
    abnormal_behavior_count = 0,
    locked_until = NULL,
    auth_version = auth_version + 1,
    deleted = 0,
    updated_time = CURRENT_TIMESTAMP(3);

INSERT INTO sys_user_role (user_id, role_id)
SELECT u.id, r.id
FROM sys_user u
JOIN sys_role r ON r.role_code = 'ROLE_STUDENT'
WHERE u.username IN ('wskid01', 'wsupper01', 'wsteen01', 'e2esenior01', 'student002')
  AND NOT EXISTS (
      SELECT 1
      FROM sys_user_role relation
      WHERE relation.user_id = u.id
        AND relation.role_id = r.id
  );

INSERT INTO sys_user_role (user_id, role_id)
SELECT u.id, r.id
FROM sys_user u
JOIN sys_role r ON r.role_code = 'ROLE_TEACHER'
WHERE u.username = 'teacher01'
  AND NOT EXISTS (
      SELECT 1
      FROM sys_user_role relation
      WHERE relation.user_id = u.id
        AND relation.role_id = r.id
  );

INSERT INTO sys_user_role (user_id, role_id)
SELECT u.id, r.id
FROM sys_user u
JOIN sys_role r ON r.role_code = 'ROLE_ADMIN'
WHERE u.username = 'admin'
  AND NOT EXISTS (
      SELECT 1
      FROM sys_user_role relation
      WHERE relation.user_id = u.id
        AND relation.role_id = r.id
  );

INSERT INTO sys_learning_profile (user_id, school_stage, grade, textbook, interests_json)
SELECT id, 'PRIMARY_LOWER', 2, '人教版', JSON_ARRAY('绘本', '动物', '动手探索')
FROM sys_user
WHERE username = 'wskid01'
ON DUPLICATE KEY UPDATE
    school_stage = VALUES(school_stage),
    grade = VALUES(grade),
    textbook = VALUES(textbook),
    interests_json = VALUES(interests_json),
    updated_time = CURRENT_TIMESTAMP(3);

INSERT INTO sys_learning_profile (user_id, school_stage, grade, textbook, interests_json)
SELECT id, 'PRIMARY_UPPER', 5, '人教版', JSON_ARRAY('科学', '实验', '阅读')
FROM sys_user
WHERE username = 'wsupper01'
ON DUPLICATE KEY UPDATE
    school_stage = VALUES(school_stage),
    grade = VALUES(grade),
    textbook = VALUES(textbook),
    interests_json = VALUES(interests_json),
    updated_time = CURRENT_TIMESTAMP(3);

INSERT INTO sys_learning_profile (user_id, school_stage, grade, textbook, interests_json)
SELECT id, 'JUNIOR_HIGH', 8, '人教版', JSON_ARRAY('编程', '数据分析')
FROM sys_user
WHERE username = 'wsteen01'
ON DUPLICATE KEY UPDATE
    school_stage = VALUES(school_stage),
    grade = VALUES(grade),
    textbook = VALUES(textbook),
    interests_json = VALUES(interests_json),
    updated_time = CURRENT_TIMESTAMP(3);

INSERT INTO sys_learning_profile (user_id, school_stage, grade, textbook, interests_json)
SELECT id, 'SENIOR_HIGH', 10, '人教版', JSON_ARRAY('算法', '人工智能')
FROM sys_user
WHERE username = 'e2esenior01'
ON DUPLICATE KEY UPDATE
    school_stage = VALUES(school_stage),
    grade = VALUES(grade),
    textbook = VALUES(textbook),
    interests_json = VALUES(interests_json),
    updated_time = CURRENT_TIMESTAMP(3);

INSERT INTO sys_learning_profile (user_id, school_stage, grade, textbook, interests_json)
SELECT id, 'PRIMARY_LOWER', 3, '人教版', JSON_ARRAY('课程学习', '实践任务')
FROM sys_user
WHERE username = 'student002'
ON DUPLICATE KEY UPDATE
    school_stage = VALUES(school_stage),
    grade = VALUES(grade),
    textbook = VALUES(textbook),
    interests_json = VALUES(interests_json),
    updated_time = CURRENT_TIMESTAMP(3);

SELECT u.username, r.role_code, p.school_stage, p.grade
FROM sys_user u
JOIN sys_user_role ur ON ur.user_id = u.id
JOIN sys_role r ON r.id = ur.role_id
LEFT JOIN sys_learning_profile p ON p.user_id = u.id
WHERE u.username IN (
    'wskid01', 'wsupper01', 'wsteen01', 'e2esenior01',
    'student002', 'teacher01', 'admin'
)
ORDER BY u.id;
