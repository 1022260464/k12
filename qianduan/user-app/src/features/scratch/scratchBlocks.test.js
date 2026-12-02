import assert from "node:assert/strict";
import test from "node:test";
import { SCRATCH_BLOCK_DEFS, SCRATCH_TOOLBOX } from "./scratchBlocks.js";

const INPUT_TYPES = new Set(["input_value", "input_statement", "input_dummy"]);
const FIELD_TYPES = new Set(["field_dropdown", "field_input", "field_number", "field_variable"]);

function collectArguments(definition) {
  const inputs = new Set();
  const fields = new Set();

  function visit(args = []) {
    for (const argument of args) {
      if (INPUT_TYPES.has(argument.type) && argument.name) inputs.add(argument.name);
      if (FIELD_TYPES.has(argument.type) && argument.name) fields.add(argument.name);
      if (Array.isArray(argument.args)) visit(argument.args);
    }
  }

  visit(definition.args0);
  visit(definition.args1);
  visit(definition.args2);
  visit(definition.args3);
  return { inputs, fields };
}

test("Scratch toolbox entries match their custom block definitions", () => {
  const definitions = new Map(
    SCRATCH_BLOCK_DEFS()
      .filter((definition) => definition.type.startsWith("sc_"))
      .map((definition) => [definition.type, collectArguments(definition)]),
  );

  const toolbox = SCRATCH_TOOLBOX();
  for (const category of toolbox.contents) {
    for (const item of category.contents || []) {
      if (item.kind !== "block" || !item.type.startsWith("sc_")) continue;
      const definition = definitions.get(item.type);
      assert.ok(definition, `Missing definition for ${item.type}`);

      for (const inputName of Object.keys(item.inputs || {})) {
        assert.ok(
          definition.inputs.has(inputName),
          `${item.type}.${inputName} is configured as a toolbox input but is not declared as an input`,
        );
      }
      for (const fieldName of Object.keys(item.fields || {})) {
        assert.ok(
          definition.fields.has(fieldName),
          `${item.type}.${fieldName} is configured as a toolbox field but is not declared as a field`,
        );
      }
    }
  }
});
