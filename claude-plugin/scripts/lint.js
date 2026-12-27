// Every JSON file is valid and laid out the same way, and no text file has spaces at the end of a line.
import { globSync, readFileSync } from "node:fs";

const skipped = (path) => /^(node_modules|release)\//.test(path);
const problems = [];
for (const path of [...globSync("**/*.{json,md,js,sh}"), ".mcp.json", ".claude-plugin/plugin.json"]) {
  if (skipped(path)) continue;
  const text = readFileSync(path, "utf8");
  if (/[ \t]$/m.test(text)) problems.push(`${path}: spaces at the end of a line`);
  if (!text.endsWith("\n")) problems.push(`${path}: no line break at the end`);
  if (path.endsWith(".json") && text !== `${JSON.stringify(JSON.parse(text), null, 2)}\n`) problems.push(`${path}: not laid out as JSON.stringify does with two spaces`);
}
if (problems.length > 0) {
  console.error(problems.join("\n"));
  process.exit(1);
}
