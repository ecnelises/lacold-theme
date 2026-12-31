import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

// Load the standalone browser module without changing the project's module type.
const js = readFileSync(new URL("../site/preview.js", import.meta.url));
const { samples, tokens } = await import("data:text/javascript;base64," + js.toString("base64"));

function roles(source, language = "C++") {
  const parts = tokens(source, language);
  assert.equal(parts.map(([text]) => text).join(""), source);
  return parts.filter(([, role]) => ["definition", "function", "method"].includes(role));
}

assert.deepEqual(roles("std::sort(v.begin(), v.end());"), [
  ["sort", "function"], ["begin", "method"], ["end", "method"]
]);
assert.deepEqual(roles("auto v = dyn_cast<ConstantInt>(p); v -> isZero ();"), [
  ["dyn_cast", "function"], ["isZero", "method"]
]);
assert.deepEqual(roles("void Scores::update() { data.resize(32); }"), [
  ["update", "definition"], ["resize", "method"]
]);
assert.deepEqual(roles('if (x < limit) return foo(x); // x.fake()'), [["foo", "function"]]);
assert.deepEqual(roles('log("x.fake()")'), [["log", "function"]]);
assert.deepEqual(roles("raw.trim().parse::<u16>().ok()", "Rust"), [
  ["trim", "method"], ["parse", "method"], ["ok", "method"]
]);
assert.deepEqual(roles("return nil unless rhs.is_a?(Integer) && rhs.zero?", "Ruby"), [
  ["is_a", "method"], ["zero", "method"]
]);
assert.deepEqual(roles("fn process(x: i32) { run(x); }", "Rust"), [
  ["process", "definition"], ["run", "function"]
]);
assert.deepEqual(samples["C++"][1].split("\n").flatMap(line => roles(line)), [
  ["keepLowest", "definition"], ["empty", "method"], ["sort", "function"],
  ["begin", "method"], ["end", "method"], ["size", "method"], ["resize", "method"]
]);
for (const [language, [, sample]] of Object.entries(samples)) {
  for (const line of sample.split("\n")) roles(line, language);
}
