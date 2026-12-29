# Deterministic SEARCH / REPLACE Patch Specification

## Canonical Block Format
````markdown
```edit_patch
FILE: relative/path/to/file.js
<<<<<<< SEARCH
exact existing lines (with 2-3 surrounding context lines)
=======
replacement lines
>>>>>>> REPLACE
```
````

## Fail-Closed Matching Rules
1. Normalize line endings (`\r\n` -> `\n`) consistently for comparison, preserving the target file's original EOL style on write.
2. Count exact occurrences of the `SEARCH` block in the target file:
   - `count === 0`: Reject with `[PATCH_NOT_FOUND] SEARCH block did not match any lines in <file>. Re-read the file first.`
   - `count > 1`: Reject with `[PATCH_AMBIGUOUS] SEARCH block matched <count> locations in <file>. Include more surrounding context lines.`
   - `count === 1`: Produce unified diff preview, pass to `[y/N]` confirmation gate, and write atomically only after `y`.
3. Never fall back to fuzzy matching or silent overwrite on ambiguity.
