#!/usr/bin/env node
/**
 * Deterministic Agent Skills spec validator for Antigravity + Codex interoperability.
 * Accepts either AGENTS.md (mounted project) or AGENTS.md.template (master kit).
 * Exit codes: 0 = PASS, 1 = VALIDATION FAILED.
 */

import fs from 'node:fs';
import path from 'node:path';

if (process.argv.includes('--help') || process.argv.includes('-h')) {
  console.error('Usage: node validate-skills.mjs [--root <repo-dir>]');
  process.exit(0);
}

const rootIdx = process.argv.indexOf('--root');
const repoRoot = path.resolve(rootIdx !== -1 && process.argv[rootIdx + 1] ? process.argv[rootIdx + 1] : process.cwd());
const ALLOWED_FIELDS = new Set(['name', 'description', 'license', 'compatibility', 'metadata', 'allowed-tools']);
const NAME_RE = /^[a-z0-9]+(-[a-z0-9]+)*$/;

const errors = [];
const checked = [];

const agentsMdPath = path.join(repoRoot, 'AGENTS.md');
const agentsTplPath = path.join(repoRoot, 'AGENTS.md.template');
const activeAgentsPath = fs.existsSync(agentsMdPath) ? agentsMdPath : (fs.existsSync(agentsTplPath) ? agentsTplPath : null);
if (!activeAgentsPath) {
  errors.push({ file: 'AGENTS.md', error: 'Missing root AGENTS.md (or AGENTS.md.template)' });
} else {
  const bytes = fs.statSync(activeAgentsPath).size;
  const relName = path.basename(activeAgentsPath);
  checked.push({ file: relName, bytes });
  if (bytes > 12000) {
    errors.push({ file: relName, error: `Exceeds 12,000-byte cross-tool budget (${bytes} bytes)` });
  }
}

const playbooksDir = path.join(repoRoot, 'playbooks');
if (fs.existsSync(playbooksDir)) {
  for (const f of fs.readdirSync(playbooksDir).filter((x) => x.endsWith('.md'))) {
    const content = fs.readFileSync(path.join(playbooksDir, f), 'utf8');
    if (content.startsWith('---\n') || content.startsWith('---\r\n')) {
      errors.push({ file: `playbooks/${f}`, error: 'Playbooks must NOT contain YAML frontmatter (prevents trigger competition).' });
    }
  }
}

const skillsDir = path.join(repoRoot, '.agents', 'skills');
if (!fs.existsSync(skillsDir)) {
  errors.push({ file: '.agents/skills', error: 'Missing .agents/skills directory' });
} else {
  for (const entry of fs.readdirSync(skillsDir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const folder = entry.name;
    const skillPath = path.join(skillsDir, folder, 'SKILL.md');
    const rel = `.agents/skills/${folder}/SKILL.md`;
    if (!fs.existsSync(skillPath)) {
      errors.push({ file: rel, error: 'Missing required SKILL.md' });
      continue;
    }
    const raw = fs.readFileSync(skillPath, 'utf8');
    const bytes = Buffer.byteLength(raw, 'utf8');
    const lines = raw.split(/\r?\n/).length;
    checked.push({ file: rel, bytes, lines });

    if (bytes > 24000) errors.push({ file: rel, error: `Exceeds 24,000-byte limit (${bytes} bytes)` });
    if (lines > 500) errors.push({ file: rel, error: `Exceeds 500-line limit (${lines} lines)` });

    const fmMatch = raw.match(/^---\r?\n([\s\S]*?)\r?\n---/);
    if (!fmMatch) {
      errors.push({ file: rel, error: 'Missing valid YAML frontmatter delimiters (---)' });
      continue;
    }
    const fmLines = fmMatch[1].split(/\r?\n/);
    let nameVal = '';
    const descLines = [];
    let inDesc = false;

    for (const line of fmLines) {
      if (/^[a-zA-Z0-9_-]+:/.test(line)) {
        inDesc = false;
        const key = line.split(':')[0].trim();
        if (!ALLOWED_FIELDS.has(key)) {
          errors.push({ file: rel, error: `Disallowed top-level frontmatter field: ${key}` });
        }
        const rest = line.slice(key.length + 1).trim();
        if (key === 'name') nameVal = rest.replace(/^["']|["']$/g, '');
        if (key === 'description') {
          if (rest === '>-' || rest === '>' || rest === '|-' || rest === '|') {
            inDesc = true;
          } else {
            descLines.push(rest.replace(/^["']|["']$/g, ''));
          }
        }
      } else if (inDesc && /^\s+/.test(line)) {
        descLines.push(line.trim());
      }
    }

    if (!nameVal) {
      errors.push({ file: rel, error: 'Missing required frontmatter field: name' });
    } else {
      if (!NAME_RE.test(nameVal) || nameVal.length > 64) {
        errors.push({ file: rel, error: `Invalid skill name format: "${nameVal}"` });
      }
      if (nameVal !== folder) {
        errors.push({ file: rel, error: `Skill name "${nameVal}" does not match folder name "${folder}"` });
      }
    }

    const desc = descLines.join(' ').trim();
    if (!desc) {
      errors.push({ file: rel, error: 'Missing required frontmatter field: description' });
    } else if (desc.length > 1024) {
      errors.push({ file: rel, error: `Description exceeds 1024 chars (${desc.length})` });
    }
  }
}

const report = { repoRoot, status: errors.length === 0 ? 'PASS' : 'FAIL', checked, errors };
process.stdout.write(JSON.stringify(report, null, 2) + '\n');
if (errors.length > 0) {
  console.error(`[FAIL] Skill validation failed with ${errors.length} error(s).`);
  process.exit(1);
}
console.error(`[PASS] Validated ${checked.length} skill/rule file(s) with 0 errors.`);
process.exit(0);
