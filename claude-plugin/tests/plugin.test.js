import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";
import { test } from "node:test";

const read = (path) => readFileSync(new URL(`../${path}`, import.meta.url), "utf8");
const json = (path) => JSON.parse(read(path));
const skill = read("skills/work-with-files/SKILL.md");
const tools = json("tests/tools.json");
const inCode = (text) => [...text.matchAll(/`([^`\n]+)`/g)].map(([, code]) => code);

/** The rows of the table "Pick the tool". */
const rows = skill
  .split("\n")
  .filter((line) => line.startsWith("| ") && !line.startsWith("| The user wants"))
  .map((line) => line.split("|").map((cell) => cell.trim()));

test("the package and the plugin have the same version", () => {
  assert.equal(json("package.json").version, json(".claude-plugin/plugin.json").version);
});

test("the plugin talks to our server for Claude and to no other", () => {
  assert.deepEqual(json(".mcp.json"), { mcpServers: { novitora: { type: "http", url: "https://mcp.novitora.com/claude" } } });
});

test("the plugin's picture is there", () => {
  assert.ok(existsSync(new URL(`../${json(".claude-plugin/plugin.json").icon}`, import.meta.url)));
});

test("each row names one tool of the server, and only options of that tool", () => {
  assert.ok(rows.length > 0);
  for (const [, wish, tool, options] of rows) {
    const [name, ...others] = inCode(tool);
    assert.ok(name in tools && others.length === 0, `${wish}: ${tool} is not one tool of the server`);
    for (const option of inCode(options).filter((code) => /^[a-z]+(_[a-z]+)*$/.test(code) && code !== "pdf"))
      assert.ok(tools[name].includes(option), `${name} has no option ${option}`);
  }
});

test("the skill speaks of every tool", () => {
  const named = new Set(inCode(skill));
  assert.deepEqual(Object.keys(tools).filter((name) => !named.has(name)), []);
});

test("everything in the skill that looks like a tool is one", () => {
  const looksLikeTool = inCode(skill).filter((code) => /^[a-z]+(-[a-z]+)+$/.test(code));
  assert.deepEqual(looksLikeTool.filter((name) => !(name in tools)), []);
});
