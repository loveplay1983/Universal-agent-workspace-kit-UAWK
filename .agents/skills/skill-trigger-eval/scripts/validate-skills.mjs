#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";

const root = process.argv[2] ? path.resolve(process.argv[2]) : process.cwd();
const errors = [];
const warnings = [];

const ALLOWED_FRONTMATTER_KEYS = new Set([
  "name",
  "description",
  "license",
  "compatibility",
  "metadata",
  "allowed-tools",
  "disable-model-invocation"
]);

// 1. Check AGENTS.md or AGENTS.md.template size <= 12,000 bytes
for (const candidate of ["AGENTS.md", "AGENTS.md.template"]) {
  const full = path.join(root, candidate);
  if (fs.existsSync(full)) {
    const size = fs.statSync(full).size;
    if (size > 12000) {
      errors.push(`${candidate} is ${size} bytes (exceeds 12,000-byte limit)`);
    }
  }
}

// 2. Check playbooks/*.md have NO YAML frontmatter
const playbooksDir = path.join(root, "playbooks");
if (fs.existsSync(playbooksDir)) {
  for (const fn of fs.readdirSync(playbooksDir)) {
    if (!fn.endsWith(".md")) continue;
    const text = fs.readFileSync(path.join(playbooksDir, fn), "utf8");
    if (text.startsWith("---\n") || text.startsWith("---\r\n")) {
      errors.push(`playbooks/${fn} must NOT contain YAML frontmatter (prevents accidental auto-trigger)`);
    }
  }
}

// 3. Validate all .agents/skills/*/SKILL.md
const skillsDir = path.join(root, ".agents", "skills");
let skillCount = 0;
if (fs.existsSync(skillsDir)) {
  for (const entry of fs.readdirSync(skillsDir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const skillDir = path.join(skillsDir, entry.name);
    const skillFile = path.join(skillDir, "SKILL.md");
    if (!fs.existsSync(skillFile)) {
      errors.push(`.agents/skills/${entry.name} is missing SKILL.md`);
      continue;
    }
    skillCount++;
    const content = fs.readFileSync(skillFile, "utf8");
    const lines = content.split(/\r?\n/);
    if (lines.length > 500) {
      errors.push(`.agents/skills/${entry.name}/SKILL.md has ${lines.length} lines (limit: 500)`);
    }
    const fmMatch = content.match(/^---\r?\n([\s\S]*?)\r?\n---/);
    if (!fmMatch) {
      errors.push(`.agents/skills/${entry.name}/SKILL.md is missing YAML frontmatter`);
      continue;
    }
    const fmLines = fmMatch[1].split(/\r?\n/);
    const keys = new Map();
    for (const rawLine of fmLines) {
      if (!rawLine.trim() || rawLine.trim().startsWith("#")) continue;
      // Indented child keys (e.g. under metadata:) are allowed
      if (/^\s+/.test(rawLine)) continue;
      const idx = rawLine.indexOf(":");
      if (idx === -1) continue;
      const key = rawLine.slice(0, idx).trim();
      const val = rawLine.slice(idx + 1).trim();
      if (!ALLOWED_FRONTMATTER_KEYS.has(key)) {
        errors.push(`.agents/skills/${entry.name}/SKILL.md has unsupported frontmatter key '${key}'`);
      }
      keys.set(key, val);
    }
    if (!keys.has("name") || !keys.has("description")) {
      errors.push(`.agents/skills/${entry.name}/SKILL.md must define both 'name' and 'description'`);
    } else if (keys.get("name") !== entry.name) {
      errors.push(`.agents/skills/${entry.name}/SKILL.md frontmatter name '${keys.get("name")}' != folder '${entry.name}'`);
    }
    if (keys.get("disable-model-invocation") === "true") {
      const openaiYaml = path.join(skillDir, "agents", "openai.yaml");
      if (!fs.existsSync(openaiYaml)) {
        warnings.push(
          `.agents/skills/${entry.name} sets disable-model-invocation: true without agents/openai.yaml (Codex relies on agents/openai.yaml for allow_implicit_invocation: false)`
        );
      }
    }
  }
}

if (warnings.length > 0) {
  console.warn(`Warnings (${warnings.length}):`);
  for (const w of warnings) console.warn("  - " + w);
}
if (errors.length > 0) {
  console.error(`Skill validation FAILED (${errors.length} error(s)):`);
  for (const e of errors) console.error("  - " + e);
  process.exit(1);
}
console.log(`Skill validation PASSED (${skillCount} skill(s) checked in ${root}).`);
