import assert from "node:assert/strict";
import test from "node:test";
import { PLAYABLE_CODES, buildChallengeWorlds } from "./challengeWorlds.js";

const categoryByCode = {
  "computer_vision.object_detection": ["category.computer_vision", "计算机视觉"],
  "computing.algorithm_basics": ["category.computing", "计算思维"],
  "computing.loop_basics": ["category.computing", "计算思维"],
  "data_literacy.privacy_basics": ["category.data_literacy", "数据素养"],
  "data_literacy.what_is_data": ["category.data_literacy", "数据素养"],
  "generative_ai.agents_basics": ["category.generative_ai", "生成式人工智能"],
  "generative_ai.copyright_originality": ["category.generative_ai", "生成式人工智能"],
  "generative_ai.hallucination": ["category.generative_ai", "生成式人工智能"],
  "generative_ai.prompt_basics": ["category.generative_ai", "生成式人工智能"],
  "generative_ai.rag_basics": ["category.generative_ai", "生成式人工智能"],
  "generative_ai.responsible_use": ["category.generative_ai", "生成式人工智能"],
  "machine_learning.classification_regression": ["category.machine_learning", "机器学习"],
  "machine_learning.data_bias": ["category.machine_learning", "机器学习"],
  "machine_learning.embedding_intro": ["category.machine_learning", "机器学习"],
  "machine_learning.features_labels": ["category.machine_learning", "机器学习"],
  "machine_learning.image_classification": ["category.machine_learning", "机器学习"],
  "machine_learning.neural_network_basics": ["category.machine_learning", "机器学习"],
  "machine_learning.overfitting": ["category.machine_learning", "机器学习"],
  "machine_learning.supervised_learning": ["category.machine_learning", "机器学习"],
  "machine_learning.train_test_split": ["category.machine_learning", "机器学习"],
};

const points = [...PLAYABLE_CODES].map((code, index) => {
  const [categoryCode, categoryTitle] = categoryByCode[code];
  return {
    code,
    title: code,
    categoryCode,
    categoryTitle,
    stages: ["初中", "高中"],
    difficulty: (index % 4) + 1,
  };
});

test("junior and senior challenge maps keep all playable knowledge levels", () => {
  for (const stage of ["JUNIOR_HIGH", "SENIOR_HIGH"]) {
    const worlds = buildChallengeWorlds({ points }, stage);
    const levels = worlds.flatMap((world) => world.levels);
    assert.equal(levels.length, PLAYABLE_CODES.size);
    assert.deepEqual(new Set(levels.map((level) => level.code)), PLAYABLE_CODES);
  }
});
