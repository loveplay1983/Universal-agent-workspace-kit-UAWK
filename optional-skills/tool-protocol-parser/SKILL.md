---
name: tool-protocol-parser
description: >-
  Hardens LLM text-to-tool parsing, reasoning block stripping, deterministic
  SEARCH/REPLACE file patching, and character-budget context compaction for web-chat
  coding agents without native tool JSON APIs. Use when modifying src/parser.js,
  src/prompt.js, or prompts/deepseek-web-system.md, or fixing malformed XML/JSON
  tool calls and Windows newline/backslash escapes. Do NOT use for Chrome CDP
  automation (use cdp-bridge-dev) or path/shell security checks (use sandbox-security-audit).
metadata:
  version: "1.0"
---

# Tool Protocol Parser & Context Compactor

## Core Failure Modes to Eliminate
1. DeepSeek web replies leak `<think>...</think>` or collapsible reasoning text before tool blocks.
2. Parallel XML tool calls frequently collapse or corrupt closing tags (`</invoke>` -> `invinvoke>`).
3. JSON-escaped multiline code with Windows `\` and `\r\n` routinely fails `JSON.parse`.
4. Unbounded multi-turn history silently hits DeepSeek web's ~40,000-character truncation ceiling.

## Deterministic Parsing Pipeline
1. **Strip Reasoning First**: Remove `<think>...</think>` and dangling `</thinking>` tags before running any tool extractor.
2. **Enforce 1 Tool Call Per Turn**: System prompt instructs DeepSeek to emit **at most 1 tool block per turn**. If multiple appear, execute only the first or request a clean retry.
3. **Prefer `SEARCH / REPLACE` Over Full-File JSON**:
   - Parse exact fenced patch blocks (`<<<<<<< SEARCH` / `=======` / `>>>>>>> REPLACE`).
   - **Fail Closed**: If `SEARCH` matches `0` times or `> 1` times in the target file, reject with an actionable error (never guess or silently overwrite).
4. **Layered Recovery + Circuit Breaker**:
   - Layer 1: Strict protocol block parse.
   - Layer 2: Lenient regex recovery for `<tool_call>` / `<invoke>` / `<function=...>`.
   - If malformed XML/tool text is detected, do NOT mark turn complete—return a structured format error (max 2 retries; on 3rd consecutive failure, pause and alert user).
5. **Character-Budget Compactor (`src/prompt.js`)**:
   - Keep full tool outputs only for the most recent 2 turns.
   - Fold outputs older than 2 turns into 1-line `[tool: <name>, path: <file>, status: <ok/err>, bytes: <N>]` summaries so total prompt stays safely under `MAX_PROMPT_CHARS` (default `28000`).

## Verification
- Run `node --test test/parser.test.js` covering: `<think>` stripping, multiline Bash/JS code, Windows paths (`C:\Users\new\resources`), ambiguous `SEARCH/REPLACE` rejection, and 10-turn context compaction under budget.

## Reference
- Read `references/search-replace-spec.md` for exact block delimiters and edge-case rules.
