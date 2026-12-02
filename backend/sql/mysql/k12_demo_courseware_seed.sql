-- Published demo courseware for the four school stages. Idempotent.
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
USE k12_business;

INSERT INTO agent_courseware (
    courseware_id, title, stage, topic_code, slide_count,
    document_json, status, created_by, publish_time
) VALUES
(
    'cw-demo-lower-primary',
    '小水滴的奇妙旅行',
    'lower_primary',
    'science.water_cycle',
    4,
    '{"title":"小水滴的奇妙旅行","subtitle":"认识水的三种形态","stage":"lower_primary","topic_code":"science.water_cycle","slides":[{"type":"cover","title":"小水滴的奇妙旅行","subtitle":"认识水的三种形态"},{"type":"concept","title":"小水滴会变身","bullets":["太阳让它变轻，飞上天。","冷的时候，它会变成小冰晶。"],"narration":"小水滴会跟着温度变来变去。"},{"type":"quiz","question":"天气很冷时，小水滴可能变成什么？","options":["小冰晶","一团火","一棵树"],"answer":0,"explanation":"温度降低时，水可以结成冰。"},{"type":"summary","title":"今天学会了","points":["水会变成水蒸气。","水也会结成冰。"]}]}',
    'PUBLISHED',
    'admin',
    CURRENT_TIMESTAMP(3)
),
(
    'cw-demo-upper-primary',
    '认识太阳系',
    'upper_primary',
    'science.solar_system',
    4,
    '{"title":"认识太阳系","subtitle":"从太阳出发认识行星","stage":"upper_primary","topic_code":"science.solar_system","slides":[{"type":"cover","title":"认识太阳系","subtitle":"从太阳出发认识行星"},{"type":"concept","title":"太阳系大家庭","bullets":["太阳是太阳系的中心天体。","行星沿各自的轨道绕太阳运行。"],"narration":"太阳的引力让行星留在各自的轨道上。"},{"type":"quiz","question":"太阳系中质量最大的天体是？","options":["太阳","地球","月球"],"answer":0,"explanation":"太阳集中了太阳系绝大部分质量。"},{"type":"summary","title":"知识回顾","points":["太阳是恒星。","行星绕太阳运行。"]}]}',
    'PUBLISHED',
    'admin',
    CURRENT_TIMESTAMP(3)
),
(
    'cw-demo-middle-school',
    '从数据到模型：训练集、测试集与准确率',
    'middle_school',
    'machine_learning.data_splitting',
    4,
    '{"title":"从数据到模型：训练集、测试集与准确率","subtitle":"用可信数据评价模型","stage":"middle_school","topic_code":"machine_learning.data_splitting","slides":[{"type":"cover","title":"从数据到模型","subtitle":"训练集、测试集与准确率"},{"type":"concept","title":"为什么要分开数据","bullets":["训练集用于学习参数。","测试集用于检查对新样本的泛化能力。"],"narration":"只能用未参与训练的数据公正评价模型。"},{"type":"quiz","question":"哪类数据适合用于最终评价模型？","options":["未参与训练的测试集","训练集中的全部样本","模型输出本身"],"answer":0,"explanation":"独立测试集才能检验模型是否只会记住训练样本。"},{"type":"summary","title":"方法总结","points":["训练与测试数据要分开。","准确率要结合任务和样本分布解释。"]}]}',
    'PUBLISHED',
    'admin',
    CURRENT_TIMESTAMP(3)
),
(
    'cw-demo-high-school',
    '冒泡排序与算法思维',
    'high_school',
    'sorting.bubble_sort',
    4,
    '{"title":"冒泡排序与算法思维","subtitle":"从相邻交换理解排序过程","stage":"high_school","topic_code":"sorting.bubble_sort","slides":[{"type":"cover","title":"冒泡排序与算法思维","subtitle":"从相邻交换理解排序过程"},{"type":"concept","title":"一轮比较做什么","bullets":["依次比较相邻元素。","逆序时交换位置。"],"narration":"每一轮都会把当前未排序部分的最大值移到末尾。"},{"type":"quiz","question":"升序冒泡排序每一轮通常把什么元素移到末尾？","options":["剩余元素中的最大值","剩余元素中的最小值","第一个元素"],"answer":0,"explanation":"升序排序的一轮会把当前最大值送到未排序区间末尾。"},{"type":"summary","title":"复杂度与边界","points":["最坏时间复杂度为 O(n²)。","已有序时可提前结束。"]}]}',
    'PUBLISHED',
    'admin',
    CURRENT_TIMESTAMP(3)
)
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    stage = VALUES(stage),
    topic_code = VALUES(topic_code),
    slide_count = VALUES(slide_count),
    document_json = VALUES(document_json),
    status = 'PUBLISHED',
    publish_time = COALESCE(publish_time, VALUES(publish_time)),
    updated_time = CURRENT_TIMESTAMP(3);

SELECT courseware_id, title, stage, status
FROM agent_courseware
WHERE courseware_id LIKE 'cw-demo-%'
ORDER BY courseware_id;
