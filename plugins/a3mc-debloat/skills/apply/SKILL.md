---
name: apply
description: Apply candidates from a prior /a3mc-debloat:audit report. Spawns the debloat-applier sub-agent, which re-verifies each candidate, removes it batch by batch, runs the gate after each batch, reverts any batch that fails, and writes DEBLOAT-APPLY.md next to the report. Requires a clean working tree. Never commits.
argument-hint: [report path | scope slug] [ID,ID,...] [simplify] [ID: decision ...]
model: sonnet
disable-model-invocation: true
allowed-tools: Bash(ls *), Bash(git *), Bash(wc *), Bash(head *), Bash(echo *), Bash(grep *)
---

Available debloat reports (newest first): !`ls -1dt audit/*-debloat-*/ 2>/dev/null | head -10 || true`
Git repo: !`git rev-parse --is-inside-work-tree 2>/dev/null || echo "no"`
Uncommitted changes: !`git status --porcelain 2>/dev/null | wc -l`
Gate named by the project: !`grep -nE 'cargo +(xtask|clippy|test|nextest)' CLAUDE.md 2>/dev/null | head -6 || true`
Cargo workspace: !`ls Cargo.toml 2>/dev/null || echo "no Cargo.toml in this directory"`

**User input:** $ARGUMENTS

Resolve the input:

- First token: a path to a `REPORT.md`, a directory under `audit/`, or a scope slug matching the newest `audit/*-debloat-<slug>*/` folder. Empty: ask the user which report from the list above.
- Candidate IDs, if any (`DEAD-01,DEP-02` or space-separated). Without IDs the applier handles every `REMOVE` candidate. `SIMPLIFY` candidates run only when named by ID or when the input contains the word `simplify`.
- Decisions for `DECIDE` candidates, written as `ID: <decision>`. A `DECIDE` candidate is applied only when its decision is stated here by the user. Do not infer one.

Stop conditions, checked before spawning:

- No `Cargo.toml` here: stop and say this skill works on Rust workspaces from their root.
- `audit/` is not ignored (`git check-ignore -q audit/x` fails): append the line `/audit/` to `.git/info/exclude` and tell the user, so the reports do not count as uncommitted changes.
- Not a git repository: stop. The revert procedure needs git.
- Uncommitted changes: stop. Tell the user to commit first. The applier refuses a tree with uncommitted changes, so there is no override.
- The report's Baseline shows a failing gate or failing tests: tell the user. The applier will re-run the baseline and refuse if it still fails.

Spawn the `debloat-applier` sub-agent with the Agent tool (`subagent_type: a3mc-debloat:debloat-applier`). The prompt must contain:

1. The explicit report path.
2. The ID list, or "all REMOVE", or "all REMOVE and SIMPLIFY" when the user wrote `simplify`.
3. The user's decisions for `DECIDE` candidates, verbatim, and any user constraints (no public API changes, keep item X).
4. The gate commands, as in `/a3mc-debloat:audit`.
5. The instruction to follow its own definition, to run the Final Gate, not to commit or stage, and to return `REPORT PATH: <path>` followed by the complete apply report as text.

When the sub-agent returns:

- Persist the report: write everything after the `REPORT PATH:` line, unchanged, to that path with the Write tool.
- If Status is `TREE_NOT_RESTORED`: say so first, show `git status --porcelain` and `git diff --stat`, and stop. Do not attempt a repair without the user.
- Relay the Summary table, the Totals, and the Final Gate block verbatim.
- Relay every `Reverted` and `Kept` entry with its reason: these are corrections to the audit.
- Relay every `Needs decision` question.
- Show `git diff --stat`. State "ready to commit" with a suggested commit message listing the applied IDs and the lines removed. Do not commit unless the user asks. To discard the whole run, the user runs `git restore .` and deletes the files listed as untracked.
