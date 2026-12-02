// Bind every chapter of the three representative courses to official knowledge points.
// IDs match k12_ai_literacy_representative_courses_seed.sql in the local demo database.

UNWIND [
  {
    courseId: 1, chapterId: 1,
    courseTitle: 'AI 小侦探：机器怎样认识世界',
    title: '第一章 AI 看见了什么',
    description: '图片、标签和训练例子是 AI 认识世界的起点。',
    codes: ['data_literacy.what_is_data']
  },
  {
    courseId: 1, chapterId: 2,
    courseTitle: 'AI 小侦探：机器怎样认识世界',
    title: '第二章 教 AI 分一分类',
    description: '理解特征、标签、图像分类与监督学习。',
    codes: [
      'machine_learning.features_labels',
      'machine_learning.image_classification',
      'machine_learning.supervised_learning'
    ]
  },
  {
    courseId: 1, chapterId: 3,
    courseTitle: 'AI 小侦探：机器怎样认识世界',
    title: '第三章 AI 也会认错',
    description: '识别数据偏差，并遵守图片隐私约定。',
    codes: ['machine_learning.data_bias', 'data_literacy.privacy_basics']
  },
  {
    courseId: 2, chapterId: 4,
    courseTitle: '从数据到模型：训练集、测试集与准确率',
    title: '第一章 从样本到数据集',
    description: '区分样本、特征和标签，检查数据代表性与偏差。',
    codes: [
      'machine_learning.features_labels',
      'machine_learning.supervised_learning',
      'machine_learning.data_bias'
    ]
  },
  {
    courseId: 2, chapterId: 5,
    courseTitle: '从数据到模型：训练集、测试集与准确率',
    title: '第二章 训练集与测试集',
    description: '理解训练测试划分、数据泄漏与过拟合。',
    codes: [
      'machine_learning.train_test_split',
      'machine_learning.overfitting',
      'machine_learning.classification_regression'
    ]
  },
  {
    courseId: 2, chapterId: 6,
    courseTitle: '从数据到模型：训练集、测试集与准确率',
    title: '第三章 准确率与错误分析',
    description: '结合错误样本、数据偏差和过拟合解释准确率。',
    codes: [
      'machine_learning.classification_regression',
      'machine_learning.data_bias',
      'machine_learning.overfitting'
    ]
  },
  {
    courseId: 2, chapterId: 14,
    courseTitle: '从数据到模型：训练集、测试集与准确率',
    title: '第四章 从图像分类到目标检测',
    description: '从整图分类扩展到物体定位，并理解神经网络的特征提取。',
    codes: [
      'machine_learning.image_classification',
      'machine_learning.neural_network_basics',
      'computer_vision.object_detection'
    ]
  },
  {
    courseId: 3, chapterId: 7,
    courseTitle: '构建可信 AI 应用：Embedding、RAG 与智能体',
    title: '第一章 Embedding 与相似度',
    description: '用向量表示语义，并比较余弦相似度。',
    codes: ['machine_learning.embedding_intro']
  },
  {
    courseId: 3, chapterId: 8,
    courseTitle: '构建可信 AI 应用：Embedding、RAG 与智能体',
    title: '第二章 RAG 与可追溯回答',
    description: '检索证据、核验引用，并识别幻觉和版权风险。',
    codes: [
      'generative_ai.rag_basics',
      'generative_ai.hallucination',
      'generative_ai.prompt_basics',
      'generative_ai.copyright_originality'
    ]
  },
  {
    courseId: 3, chapterId: 9,
    courseTitle: '构建可信 AI 应用：Embedding、RAG 与智能体',
    title: '第三章 智能体的目标、工具与反馈',
    description: '理解算法、循环、工具白名单、人工确认和负责任使用。',
    codes: [
      'generative_ai.agents_basics',
      'generative_ai.responsible_use',
      'computing.algorithm_basics',
      'computing.loop_basics'
    ]
  }
] AS row
MERGE (c:CourseChapterRef {refKey: toString(row.courseId) + ':' + toString(row.chapterId)})
SET c.courseId = row.courseId,
    c.chapterId = row.chapterId,
    c.courseTitle = row.courseTitle,
    c.title = row.title,
    c.description = row.description,
    c.published = true,
    c.updatedAt = datetime()
WITH c, row
OPTIONAL MATCH (c)-[old:COVERS]->(:KnowledgePoint)
DELETE old
WITH c, row
UNWIND row.codes AS code
MATCH (p:KnowledgePoint {code: code})
MERGE (c)-[r:COVERS]->(p)
SET r.source = 'representative-course-seed',
    r.updatedAt = datetime();

MATCH (c:CourseChapterRef)-[:COVERS]->(p:KnowledgePoint)
WHERE c.courseId IN [1, 2, 3]
RETURN c.courseId AS courseId, count(DISTINCT p.code) AS coveredCodes
ORDER BY courseId;
