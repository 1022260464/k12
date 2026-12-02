-- Ensure runtime Agent codes used by the student app exist after demo data recovery.
-- This script is idempotent and safe to run repeatedly.
USE k12_business;

INSERT INTO agent_config (code, name, type, description, status)
SELECT 'teaching-assistant', 'AI 通识教学助手', 'TEACHING',
       '按学段讲解 AI 通识主题，并展示结构化步骤或固定答案的练习。', 'ENABLED'
WHERE NOT EXISTS (
    SELECT 1
    FROM agent_config
    WHERE code = 'teaching-assistant'
);

SELECT id, code, name, type, status
FROM agent_config
WHERE code IN ('teaching-assistant', 'lower-primary-tutor')
ORDER BY code;
