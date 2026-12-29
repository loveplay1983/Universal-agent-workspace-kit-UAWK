#!/usr/bin/env node
/**
 * Universal multi-language security invariant scanner.
 * Outputs structured JSON to stdout and concise diagnostics to stderr.
 * Exit codes: 0 = PASS, 1 = VIOLATION FOUND, 2 = USAGE/IO ERROR.
 */

import fs from 'node:fs';
import path from 'node:path';

if (process.argv.includes('--help') || process.argv.includes('-h')) {
  console.error('Usage: node check-security-invariants.mjs [--root <repo-dir>]');
  process.exit(0);
}

const rootIdx = process.argv.indexOf('--root');
const repoRoot = path.resolve(rootIdx !== -1 && process.argv[rootIdx + 1] ? process.argv[rootIdx + 1] : process.cwd());

const IGNORED_DIRS = new Set([
  '.git', 'node_modules', '.venv', 'venv', '__pycache__', 'dist', 'build', '.next',
  '.agents', 'playbooks', 'prompts', 'optional-skills'
]);

const SCANNABLE_EXTS = new Set([
  '.js', '.mjs', '.cjs', '.ts', '.tsx', '.py', '.sql', '.yaml', '.yml', '.sh', '.ps1', '.md', '.json'
]);

const FORBIDDEN_FILE_PATTERNS = [
  { id: 'SENSITIVE_ENV_FILE', test: (name) => /^\.env(\..+)?$/i.test(name) && !/\.env\.(example|template|sample)$/i.test(name), message: 'Potential secret .env file found in workspace.' },
  { id: 'PRIVATE_KEY_FILE', test: (name) => /\.(pem|key)$/i.test(name) || /^id_(rsa|ed25519)$/i.test(name), message: 'Potential private key file found in workspace.' },
  { id: 'DB_BACKUP_ARTIFACT', test: (name) => /\.(bak|dmp)$/i.test(name), message: 'Database backup artifact (*.bak/*.dmp) should not reside inside a code workspace.' }
];

const FORBIDDEN_CONTENT_PATTERNS = [
  { id: 'HARDCODED_PRIVATE_KEY', regex: /-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----/g, message: 'Hardcoded private key header detected.' },
  { id: 'HARDCODED_SK_TOKEN', regex: /\bsk-[A-Za-z0-9_-]{20,}\b/g, message: 'Potential hardcoded API key (sk-...) detected.' },
  { id: 'HARDCODED_AWS_KEY', regex: /\bAKIA[0-9A-Z]{16}\b/g, message: 'Potential hardcoded AWS access key detected.' },
  { id: 'HARDCODED_GH_TOKEN', regex: /\bghp_[A-Za-z0-9]{30,}\b/g, message: 'Potential hardcoded GitHub token detected.' },
  { id: 'NODE_SHELL_TRUE', regex: /\bshell\s*:\s*true\b/g, message: 'Avoid shell: true in subprocess calls; use argument arrays with shell: false.' },
  { id: 'PYTHON_SHELL_TRUE', regex: /\bshell\s*=\s*True\b/g, message: 'Avoid shell=True in Python subprocess calls; pass an argument list.' }
];

const MAX_FILE_BYTES = 2 * 1024 * 1024;
const violations = [];
let scannedFiles = 0;

function walk(dir) {
  let entries;
  try {
    entries = fs.readdirSync(dir, { withFileTypes: true });
  } catch {
    return;
  }
  for (const entry of entries) {
    if (IGNORED_DIRS.has(entry.name)) continue;
    const full = path.join(dir, entry.name);
    const rel = path.relative(repoRoot, full).replaceAll('\\', '/');

    if (entry.isDirectory()) {
      walk(full);
      continue;
    }

    for (const fRule of FORBIDDEN_FILE_PATTERNS) {
      if (fRule.test(entry.name)) {
        violations.push({ file: rel, rule: fRule.id, message: fRule.message });
      }
    }

    const ext = path.extname(entry.name).toLowerCase();
    if (!SCANNABLE_EXTS.has(ext)) continue;

    let stat;
    try {
      stat = fs.statSync(full);
    } catch {
      continue;
    }
    if (stat.size > MAX_FILE_BYTES) continue;

    const content = fs.readFileSync(full, 'utf8');
    scannedFiles += 1;
    const lines = content.split(/\r?\n/);

    for (const rule of FORBIDDEN_CONTENT_PATTERNS) {
      if (ext === '.md' && (rule.id === 'NODE_SHELL_TRUE' || rule.id === 'PYTHON_SHELL_TRUE')) continue;
      for (let i = 0; i < lines.length; i += 1) {
        rule.regex.lastIndex = 0;
        if (rule.regex.test(lines[i])) {
          violations.push({ file: rel, line: i + 1, rule: rule.id, message: rule.message });
        }
      }
    }
  }
}

walk(repoRoot);

const result = {
  repoRoot,
  scannedFiles,
  status: violations.length === 0 ? 'PASS' : 'FAIL',
  violations
};

process.stdout.write(JSON.stringify(result, null, 2) + '\n');
if (violations.length > 0) {
  console.error(`[FAIL] Found ${violations.length} security invariant violation(s).`);
  process.exit(1);
}
console.error(`[PASS] Scanned ${scannedFiles} file(s); 0 security invariant violations.`);
process.exit(0);
