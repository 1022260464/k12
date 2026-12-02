-- Publish the three representative AI-literacy courses after Neo4j chapter COVERS are seeded.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE k12_business;

UPDATE learning_course
SET status = 1,
    updated_time = CURRENT_TIMESTAMP
WHERE deleted = 0
  AND title IN (
    CONVERT('AI 小侦探：机器怎样认识世界' USING utf8mb4) COLLATE utf8mb4_unicode_ci,
    CONVERT('从数据到模型：训练集、测试集与准确率' USING utf8mb4) COLLATE utf8mb4_unicode_ci,
    CONVERT('构建可信 AI 应用：Embedding、RAG 与智能体' USING utf8mb4) COLLATE utf8mb4_unicode_ci
  )
  AND EXISTS (
    SELECT 1
    FROM learning_course_chapter chapter
    WHERE chapter.course_id = learning_course.id
      AND chapter.deleted = 0
  );

SELECT id, title, grade_level, status
FROM learning_course
WHERE deleted = 0
  AND title IN (
    CONVERT('AI 小侦探：机器怎样认识世界' USING utf8mb4) COLLATE utf8mb4_unicode_ci,
    CONVERT('从数据到模型：训练集、测试集与准确率' USING utf8mb4) COLLATE utf8mb4_unicode_ci,
    CONVERT('构建可信 AI 应用：Embedding、RAG 与智能体' USING utf8mb4) COLLATE utf8mb4_unicode_ci
  )
ORDER BY id;
