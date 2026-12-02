import assert from "node:assert/strict";
import test from "node:test";
import { filterPointsByStage } from "./lessonWhy.js";

const points = [
  { code: "lower", stages: ["小学低年级"] },
  { code: "upper", stages: ["小学高年级"] },
  { code: "junior", stages: ["初中"] },
  { code: "senior", stages: ["高中"] },
  { code: "shared", stages: ["小学高年级", "初中"] },
  { code: "unknown", stages: [] },
];

test("challenge knowledge points follow the learner's school stage", () => {
  assert.deepEqual(
    filterPointsByStage(points, "PRIMARY_LOWER").map((point) => point.code),
    ["lower", "unknown"],
  );
  assert.deepEqual(
    filterPointsByStage(points, "JUNIOR_HIGH").map((point) => point.code),
    ["lower", "upper", "junior", "shared", "unknown"],
  );
  assert.deepEqual(
    filterPointsByStage(points, "SENIOR_HIGH").map((point) => point.code),
    ["lower", "upper", "junior", "senior", "shared", "unknown"],
  );
});
