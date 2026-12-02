import { filterPointsByStage } from "./lessonWhy.js";

export const PLAYABLE_CODES = Object.freeze(new Set([
  "computer_vision.object_detection",
  "computing.algorithm_basics",
  "computing.loop_basics",
  "data_literacy.privacy_basics",
  "data_literacy.what_is_data",
  "generative_ai.agents_basics",
  "generative_ai.copyright_originality",
  "generative_ai.hallucination",
  "generative_ai.prompt_basics",
  "generative_ai.rag_basics",
  "generative_ai.responsible_use",
  "machine_learning.classification_regression",
  "machine_learning.data_bias",
  "machine_learning.embedding_intro",
  "machine_learning.features_labels",
  "machine_learning.image_classification",
  "machine_learning.neural_network_basics",
  "machine_learning.overfitting",
  "machine_learning.supervised_learning",
  "machine_learning.train_test_split",
]));

// 小学低年级主打猫课：图像分类有专用低龄题库，虽标注初中起步也放进闯关地图。
const LOWER_PRIMARY_EXTRA = Object.freeze(new Set(["machine_learning.image_classification"]));

/**
 * 把本学段可玩的知识点完整分组为闯关世界，不再按世界数或单世界关卡数截断。
 */
export function buildChallengeWorlds(graph, stage, masteryByCode = new Map()) {
  const points = Array.isArray(graph?.points) ? graph.points : [];
  if (!points.length) return [];
  const playable = points.filter((point) => PLAYABLE_CODES.has(point.code));
  const keptCodes = new Set(filterPointsByStage(playable, stage).map((point) => point.code));
  if (stage === "PRIMARY_LOWER") LOWER_PRIMARY_EXTRA.forEach((code) => keptCodes.add(code));
  (masteryByCode || new Map()).forEach((_row, code) => keptCodes.add(code));
  const kept = playable.filter((point) => keptCodes.has(point.code));
  if (!kept.length) return [];

  const byCategory = new Map();
  kept.forEach((point) => {
    const key = point.categoryCode || "other";
    if (!byCategory.has(key)) {
      byCategory.set(key, { id: key, title: point.categoryTitle || "综合挑战", points: [] });
    }
    byCategory.get(key).points.push(point);
  });

  return [...byCategory.values()]
    .map((world) => ({
      ...world,
      minDifficulty: Math.min(...world.points.map((point) => point.difficulty || 3)),
    }))
    .sort((a, b) => a.minDifficulty - b.minDifficulty || a.title.localeCompare(b.title))
    .map((world) => ({
      ...world,
      levels: world.points
        .slice()
        .sort((a, b) => (a.difficulty || 3) - (b.difficulty || 3) || String(a.code).localeCompare(String(b.code))),
    }));
}
