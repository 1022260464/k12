USE k12_business;

-- Repair text that was stored as UTF-8 bytes reinterpreted as latin1.
-- The CASE guards make this safe to run repeatedly: already-correct values
-- do not match the mojibake markers and are left untouched.

UPDATE agent_config
SET
    name = CASE
        WHEN name LIKE BINARY '%ä%' OR name LIKE BINARY '%å%'
          OR name LIKE BINARY '%æ%' OR name LIKE BINARY '%ç%'
          OR name LIKE BINARY '%Ã%' OR name LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(name USING latin1)) USING utf8mb4)
        ELSE name
    END,
    description = CASE
        WHEN description LIKE BINARY '%ä%' OR description LIKE BINARY '%å%'
          OR description LIKE BINARY '%æ%' OR description LIKE BINARY '%ç%'
          OR description LIKE BINARY '%Ã%' OR description LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(description USING latin1)) USING utf8mb4)
        ELSE description
    END
WHERE name LIKE BINARY '%ä%' OR name LIKE BINARY '%å%'
   OR name LIKE BINARY '%æ%' OR name LIKE BINARY '%ç%'
   OR name LIKE BINARY '%Ã%' OR name LIKE BINARY '%Â%'
   OR description LIKE BINARY '%ä%' OR description LIKE BINARY '%å%'
   OR description LIKE BINARY '%æ%' OR description LIKE BINARY '%ç%'
   OR description LIKE BINARY '%Ã%' OR description LIKE BINARY '%Â%';

UPDATE learning_picture_book
SET
    title = CASE
        WHEN title LIKE BINARY '%ä%' OR title LIKE BINARY '%å%'
          OR title LIKE BINARY '%æ%' OR title LIKE BINARY '%ç%'
          OR title LIKE BINARY '%Ã%' OR title LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(title USING latin1)) USING utf8mb4)
        ELSE title
    END,
    subtitle = CASE
        WHEN subtitle LIKE BINARY '%ä%' OR subtitle LIKE BINARY '%å%'
          OR subtitle LIKE BINARY '%æ%' OR subtitle LIKE BINARY '%ç%'
          OR subtitle LIKE BINARY '%Ã%' OR subtitle LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(subtitle USING latin1)) USING utf8mb4)
        ELSE subtitle
    END,
    summary = CASE
        WHEN summary LIKE BINARY '%ä%' OR summary LIKE BINARY '%å%'
          OR summary LIKE BINARY '%æ%' OR summary LIKE BINARY '%ç%'
          OR summary LIKE BINARY '%Ã%' OR summary LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(summary USING latin1)) USING utf8mb4)
        ELSE summary
    END,
    review_note = CASE
        WHEN review_note LIKE BINARY '%ä%' OR review_note LIKE BINARY '%å%'
          OR review_note LIKE BINARY '%æ%' OR review_note LIKE BINARY '%ç%'
          OR review_note LIKE BINARY '%Ã%' OR review_note LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(review_note USING latin1)) USING utf8mb4)
        ELSE review_note
    END
WHERE title LIKE BINARY '%ä%' OR title LIKE BINARY '%å%'
   OR title LIKE BINARY '%æ%' OR title LIKE BINARY '%ç%'
   OR title LIKE BINARY '%Ã%' OR title LIKE BINARY '%Â%'
   OR subtitle LIKE BINARY '%ä%' OR subtitle LIKE BINARY '%å%'
   OR subtitle LIKE BINARY '%æ%' OR subtitle LIKE BINARY '%ç%'
   OR subtitle LIKE BINARY '%Ã%' OR subtitle LIKE BINARY '%Â%'
   OR summary LIKE BINARY '%ä%' OR summary LIKE BINARY '%å%'
   OR summary LIKE BINARY '%æ%' OR summary LIKE BINARY '%ç%'
   OR summary LIKE BINARY '%Ã%' OR summary LIKE BINARY '%Â%'
   OR review_note LIKE BINARY '%ä%' OR review_note LIKE BINARY '%å%'
   OR review_note LIKE BINARY '%æ%' OR review_note LIKE BINARY '%ç%'
   OR review_note LIKE BINARY '%Ã%' OR review_note LIKE BINARY '%Â%';

UPDATE learning_picture_book_page
SET
    title = CASE
        WHEN title LIKE BINARY '%ä%' OR title LIKE BINARY '%å%'
          OR title LIKE BINARY '%æ%' OR title LIKE BINARY '%ç%'
          OR title LIKE BINARY '%Ã%' OR title LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(title USING latin1)) USING utf8mb4)
        ELSE title
    END,
    narration = CASE
        WHEN narration LIKE BINARY '%ä%' OR narration LIKE BINARY '%å%'
          OR narration LIKE BINARY '%æ%' OR narration LIKE BINARY '%ç%'
          OR narration LIKE BINARY '%Ã%' OR narration LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(narration USING latin1)) USING utf8mb4)
        ELSE narration
    END,
    prompt = CASE
        WHEN prompt LIKE BINARY '%ä%' OR prompt LIKE BINARY '%å%'
          OR prompt LIKE BINARY '%æ%' OR prompt LIKE BINARY '%ç%'
          OR prompt LIKE BINARY '%Ã%' OR prompt LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(prompt USING latin1)) USING utf8mb4)
        ELSE prompt
    END,
    alt_text = CASE
        WHEN alt_text LIKE BINARY '%ä%' OR alt_text LIKE BINARY '%å%'
          OR alt_text LIKE BINARY '%æ%' OR alt_text LIKE BINARY '%ç%'
          OR alt_text LIKE BINARY '%Ã%' OR alt_text LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(alt_text USING latin1)) USING utf8mb4)
        ELSE alt_text
    END
WHERE title LIKE BINARY '%ä%' OR title LIKE BINARY '%å%'
   OR title LIKE BINARY '%æ%' OR title LIKE BINARY '%ç%'
   OR title LIKE BINARY '%Ã%' OR title LIKE BINARY '%Â%'
   OR narration LIKE BINARY '%ä%' OR narration LIKE BINARY '%å%'
   OR narration LIKE BINARY '%æ%' OR narration LIKE BINARY '%ç%'
   OR narration LIKE BINARY '%Ã%' OR narration LIKE BINARY '%Â%'
   OR prompt LIKE BINARY '%ä%' OR prompt LIKE BINARY '%å%'
   OR prompt LIKE BINARY '%æ%' OR prompt LIKE BINARY '%ç%'
   OR prompt LIKE BINARY '%Ã%' OR prompt LIKE BINARY '%Â%'
   OR alt_text LIKE BINARY '%ä%' OR alt_text LIKE BINARY '%å%'
   OR alt_text LIKE BINARY '%æ%' OR alt_text LIKE BINARY '%ç%'
   OR alt_text LIKE BINARY '%Ã%' OR alt_text LIKE BINARY '%Â%';

UPDATE learning_visual_programming_mission
SET
    title = CASE
        WHEN title LIKE BINARY '%ä%' OR title LIKE BINARY '%å%'
          OR title LIKE BINARY '%æ%' OR title LIKE BINARY '%ç%'
          OR title LIKE BINARY '%Ã%' OR title LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(title USING latin1)) USING utf8mb4)
        ELSE title
    END,
    short_title = CASE
        WHEN short_title LIKE BINARY '%ä%' OR short_title LIKE BINARY '%å%'
          OR short_title LIKE BINARY '%æ%' OR short_title LIKE BINARY '%ç%'
          OR short_title LIKE BINARY '%Ã%' OR short_title LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(short_title USING latin1)) USING utf8mb4)
        ELSE short_title
    END,
    description = CASE
        WHEN description LIKE BINARY '%ä%' OR description LIKE BINARY '%å%'
          OR description LIKE BINARY '%æ%' OR description LIKE BINARY '%ç%'
          OR description LIKE BINARY '%Ã%' OR description LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(description USING latin1)) USING utf8mb4)
        ELSE description
    END,
    story = CASE
        WHEN story LIKE BINARY '%ä%' OR story LIKE BINARY '%å%'
          OR story LIKE BINARY '%æ%' OR story LIKE BINARY '%ç%'
          OR story LIKE BINARY '%Ã%' OR story LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(story USING latin1)) USING utf8mb4)
        ELSE story
    END,
    goal = CASE
        WHEN goal LIKE BINARY '%ä%' OR goal LIKE BINARY '%å%'
          OR goal LIKE BINARY '%æ%' OR goal LIKE BINARY '%ç%'
          OR goal LIKE BINARY '%Ã%' OR goal LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(goal USING latin1)) USING utf8mb4)
        ELSE goal
    END,
    hint = CASE
        WHEN hint LIKE BINARY '%ä%' OR hint LIKE BINARY '%å%'
          OR hint LIKE BINARY '%æ%' OR hint LIKE BINARY '%ç%'
          OR hint LIKE BINARY '%Ã%' OR hint LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(hint USING latin1)) USING utf8mb4)
        ELSE hint
    END,
    badge = CASE
        WHEN badge LIKE BINARY '%ä%' OR badge LIKE BINARY '%å%'
          OR badge LIKE BINARY '%æ%' OR badge LIKE BINARY '%ç%'
          OR badge LIKE BINARY '%Ã%' OR badge LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(badge USING latin1)) USING utf8mb4)
        ELSE badge
    END,
    reflection = CASE
        WHEN reflection LIKE BINARY '%ä%' OR reflection LIKE BINARY '%å%'
          OR reflection LIKE BINARY '%æ%' OR reflection LIKE BINARY '%ç%'
          OR reflection LIKE BINARY '%Ã%' OR reflection LIKE BINARY '%Â%'
        THEN CONVERT(BINARY(CONVERT(reflection USING latin1)) USING utf8mb4)
        ELSE reflection
    END
WHERE title LIKE BINARY '%ä%' OR title LIKE BINARY '%å%'
   OR title LIKE BINARY '%æ%' OR title LIKE BINARY '%ç%'
   OR title LIKE BINARY '%Ã%' OR title LIKE BINARY '%Â%'
   OR short_title LIKE BINARY '%ä%' OR short_title LIKE BINARY '%å%'
   OR short_title LIKE BINARY '%æ%' OR short_title LIKE BINARY '%ç%'
   OR short_title LIKE BINARY '%Ã%' OR short_title LIKE BINARY '%Â%'
   OR description LIKE BINARY '%ä%' OR description LIKE BINARY '%å%'
   OR description LIKE BINARY '%æ%' OR description LIKE BINARY '%ç%'
   OR description LIKE BINARY '%Ã%' OR description LIKE BINARY '%Â%'
   OR story LIKE BINARY '%ä%' OR story LIKE BINARY '%å%'
   OR story LIKE BINARY '%æ%' OR story LIKE BINARY '%ç%'
   OR story LIKE BINARY '%Ã%' OR story LIKE BINARY '%Â%'
   OR goal LIKE BINARY '%ä%' OR goal LIKE BINARY '%å%'
   OR goal LIKE BINARY '%æ%' OR goal LIKE BINARY '%ç%'
   OR goal LIKE BINARY '%Ã%' OR goal LIKE BINARY '%Â%'
   OR hint LIKE BINARY '%ä%' OR hint LIKE BINARY '%å%'
   OR hint LIKE BINARY '%æ%' OR hint LIKE BINARY '%ç%'
   OR hint LIKE BINARY '%Ã%' OR hint LIKE BINARY '%Â%'
   OR badge LIKE BINARY '%ä%' OR badge LIKE BINARY '%å%'
   OR badge LIKE BINARY '%æ%' OR badge LIKE BINARY '%ç%'
   OR badge LIKE BINARY '%Ã%' OR badge LIKE BINARY '%Â%'
   OR reflection LIKE BINARY '%ä%' OR reflection LIKE BINARY '%å%'
   OR reflection LIKE BINARY '%æ%' OR reflection LIKE BINARY '%ç%'
   OR reflection LIKE BINARY '%Ã%' OR reflection LIKE BINARY '%Â%';
