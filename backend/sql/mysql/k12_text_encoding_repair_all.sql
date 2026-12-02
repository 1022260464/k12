-- Repairs UTF-8 text that was decoded as latin1 and then stored again.
-- The guards make the script repeatable and leave correct values untouched.

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
START TRANSACTION;

USE k12_auth;

UPDATE sys_permission
SET
    permission_name = CASE
        WHEN permission_name LIKE BINARY '%ä%'
          OR permission_name LIKE BINARY '%å%'
          OR permission_name LIKE BINARY '%æ%'
          OR permission_name LIKE BINARY '%ç%'
          OR permission_name LIKE BINARY '%Ã%'
          OR permission_name LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(permission_name USING latin1)) USING utf8mb4)
        ELSE permission_name
    END,
    description = CASE
        WHEN description LIKE BINARY '%ä%'
          OR description LIKE BINARY '%å%'
          OR description LIKE BINARY '%æ%'
          OR description LIKE BINARY '%ç%'
          OR description LIKE BINARY '%Ã%'
          OR description LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(description USING latin1)) USING utf8mb4)
        ELSE description
    END
WHERE permission_name LIKE BINARY '%ä%'
   OR permission_name LIKE BINARY '%å%'
   OR permission_name LIKE BINARY '%æ%'
   OR permission_name LIKE BINARY '%ç%'
   OR permission_name LIKE BINARY '%Ã%'
   OR permission_name LIKE BINARY '%Â%'
   OR description LIKE BINARY '%ä%'
   OR description LIKE BINARY '%å%'
   OR description LIKE BINARY '%æ%'
   OR description LIKE BINARY '%ç%'
   OR description LIKE BINARY '%Ã%'
   OR description LIKE BINARY '%Â%';

USE k12_business;

UPDATE learning_visual_programming_mission
SET
    steps_json = CASE
        WHEN (
            CAST(steps_json AS CHAR) LIKE BINARY '%ä%'
            OR CAST(steps_json AS CHAR) LIKE BINARY '%å%'
            OR CAST(steps_json AS CHAR) LIKE BINARY '%æ%'
            OR CAST(steps_json AS CHAR) LIKE BINARY '%ç%'
            OR CAST(steps_json AS CHAR) LIKE BINARY '%Ã%'
            OR CAST(steps_json AS CHAR) LIKE BINARY '%Â%'
        ) AND JSON_VALID(
            CONVERT(BINARY(CONVERT(CAST(steps_json AS CHAR) USING latin1)) USING utf8mb4)
        )
        THEN CAST(
            CONVERT(BINARY(CONVERT(CAST(steps_json AS CHAR) USING latin1)) USING utf8mb4)
            AS JSON
        )
        ELSE steps_json
    END,
    concepts_json = CASE
        WHEN (
            CAST(concepts_json AS CHAR) LIKE BINARY '%ä%'
            OR CAST(concepts_json AS CHAR) LIKE BINARY '%å%'
            OR CAST(concepts_json AS CHAR) LIKE BINARY '%æ%'
            OR CAST(concepts_json AS CHAR) LIKE BINARY '%ç%'
            OR CAST(concepts_json AS CHAR) LIKE BINARY '%Ã%'
            OR CAST(concepts_json AS CHAR) LIKE BINARY '%Â%'
        ) AND JSON_VALID(
            CONVERT(BINARY(CONVERT(CAST(concepts_json AS CHAR) USING latin1)) USING utf8mb4)
        )
        THEN CAST(
            CONVERT(BINARY(CONVERT(CAST(concepts_json AS CHAR) USING latin1)) USING utf8mb4)
            AS JSON
        )
        ELSE concepts_json
    END,
    config_json = CASE
        WHEN (
            CAST(config_json AS CHAR) LIKE BINARY '%ä%'
            OR CAST(config_json AS CHAR) LIKE BINARY '%å%'
            OR CAST(config_json AS CHAR) LIKE BINARY '%æ%'
            OR CAST(config_json AS CHAR) LIKE BINARY '%ç%'
            OR CAST(config_json AS CHAR) LIKE BINARY '%Ã%'
            OR CAST(config_json AS CHAR) LIKE BINARY '%Â%'
        ) AND JSON_VALID(
            CONVERT(BINARY(CONVERT(CAST(config_json AS CHAR) USING latin1)) USING utf8mb4)
        )
        THEN CAST(
            CONVERT(BINARY(CONVERT(CAST(config_json AS CHAR) USING latin1)) USING utf8mb4)
            AS JSON
        )
        ELSE config_json
    END
WHERE CAST(steps_json AS CHAR) LIKE BINARY '%ä%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%å%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%æ%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%ç%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%Ã%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%Â%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%ä%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%å%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%æ%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%ç%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%Ã%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%Â%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%ä%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%å%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%æ%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%ç%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%Ã%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%Â%';

COMMIT;

SELECT 'sys_permission' AS source,
       COUNT(*) AS remaining_affected_rows
FROM k12_auth.sys_permission
WHERE permission_name LIKE BINARY '%ä%'
   OR permission_name LIKE BINARY '%å%'
   OR permission_name LIKE BINARY '%æ%'
   OR permission_name LIKE BINARY '%ç%'
   OR permission_name LIKE BINARY '%Ã%'
   OR permission_name LIKE BINARY '%Â%'
   OR description LIKE BINARY '%ä%'
   OR description LIKE BINARY '%å%'
   OR description LIKE BINARY '%æ%'
   OR description LIKE BINARY '%ç%'
   OR description LIKE BINARY '%Ã%'
   OR description LIKE BINARY '%Â%';

SELECT 'learning_visual_programming_mission' AS source,
       COUNT(*) AS remaining_affected_rows
FROM k12_business.learning_visual_programming_mission
WHERE CAST(steps_json AS CHAR) LIKE BINARY '%ä%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%å%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%æ%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%ç%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%Ã%'
   OR CAST(steps_json AS CHAR) LIKE BINARY '%Â%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%ä%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%å%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%æ%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%ç%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%Ã%'
   OR CAST(concepts_json AS CHAR) LIKE BINARY '%Â%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%ä%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%å%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%æ%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%ç%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%Ã%'
   OR CAST(config_json AS CHAR) LIKE BINARY '%Â%';
