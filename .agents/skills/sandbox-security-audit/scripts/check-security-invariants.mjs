#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";

const root = process.argv[2] ? path.resolve(process.argv[2]) : process.cwd();

const IGNORE_DIRS = new Set([
  ".git", "node_modules", ".venv", "venv", "blogenv", "__pycache__", ".pytest_cache", "dist", "build"
]);
const SCAN_EXTS = new Set([
  ".js", ".mjs", ".cjs", ".ts", ".tsx", ".py", ".sql", ".yml", ".yaml", ".sh", ".ps1", ".json", ".md"
]);
const FORBIDDEN_FILE_PATTERNS = [
  /^\.env(\..+)?$/i,
  /\.(pem|key|p12|pfx|dmp)$/i
];
const SECRET_PATTERNS = [
  { name: "OpenAI/DeepSeek style sk- key", re: /\bsk-[A-Za-z0-9_-]{20,}\b/ },
  { name: "AWS Access Key ID", re: /\bAKIA[0-9A-Z]{16}\b/ },
  { name: "GitHub PAT", re: /\bghp_[A-Za-z0-9]{30,}\b/ },
  { name: "Private Key Block", re: /-----BEGIN [A-Z ]*PRIVATE KEY-----/ }
];
const UNSAFE_EXEC_PATTERNS = [
  { name: "Python subprocess shell=True", re: /\bshell\s*=\s*True\b/ },
  { name: "Node child_process shell: true", re: /\bshell\s*:\s*true\b/ }
];

const violations = [];

function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (IGNORE_DIRS.has(entry.name)) continue;
    const full = path.join(dir, entry.name);
    const rel = path.relative(root, full).replaceAll("\\", "/");
    if (entry.isDirectory()) {
      walk(full);
      continue;
    }
    if (FORBIDDEN_FILE_PATTERNS.some((re) => re.test(entry.name)) && entry.name !== ".env.example") {
      violations.push(`[SENSITIVE_FILE] ${rel}`);
      continue;
    }
    const ext = path.extname(entry.name).toLowerCase();
    if (!SCAN_EXTS.has(ext)) continue;
    // Skip scanning this scanner script itself
    if (rel.endsWith("check-security-invariants.mjs")) continue;

    const text = fs.readFileSync(full, "utf8");
    const lines = text.split(/\r?\n/);
    lines.forEach((line, idx) => {
      for (const p of SECRET_PATTERNS) {
        if (p.re.test(line)) {
          violations.push(`[SECRET:${p.name}] ${rel}:${idx + 1}`);
        }
      }
      if (ext !== ".md") {
        for (const p of UNSAFE_EXEC_PATTERNS) {
          if (p.re.test(line)) {
            violations.push(`[UNSAFE_EXEC:${p.name}] ${rel}:${idx + 1}`);
          }
        }
      }
    });
  }
}

walk(root);

if (violations.length > 0) {
  console.error(`Security invariants FAILED (${violations.length} issue(s)):`);
  for (const v of violations) console.error("  - " + v);
  process.exit(1);
}
console.log(`Security invariants PASSED (${root}).`);
