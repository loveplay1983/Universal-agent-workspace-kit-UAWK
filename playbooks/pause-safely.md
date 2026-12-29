You own stopping execution cleanly when a blocker, ambiguity, or 3-strike failure occurs so the user can resume effortlessly later.

Scope boundary: Never force-push, never disable security checks to make a test pass, and never enter an infinite retry loop.

1. Stop all active implementation loops immediately.
2. Run `git status --short` and `git diff --stat` to capture exact workspace state.
3. Write a concise `HANDOFF.md` in the repository root (never include `.env` or secrets) containing:
   - **Completed**: What already passes tests (with exact test counts).
   - **Exact Blocker**: The specific file, error message, and the 2-3 hypotheses already tested.
   - **Recommended Next Action**: The single concrete decision or fix needed from the user.
   - **Safe Resume Command**: The exact command or prompt (`prompts/kickoff/resume-handoff.md`) to continue.
4. Leave the workspace clean and await human input.

Reply: Output a short 6-line pause notice pointing the user to `HANDOFF.md`.
