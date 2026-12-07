---
name: audit
description: Report what a Rust scope can lose without changing behavior - dead code, orphan files, unused dependencies, single-use abstractions, defensive leftovers, comment noise. Spawns the debloat-auditor sub-agent, which cannot edit source, and saves its report as audit/YYYY-MM-DD-debloat-<scope>/REPORT.md.
argument-hint: <crate | module path | file | "diff" | "diff <base>" | "workspace"> [focus: dead | deps | abstractions | defensive | comments | tests | files]
model: sonnet
allowed-tools: Bash(date *), Bash(git *), Bash(ls *), Bash(wc *), Bash(head *), Bash(echo *), Bash(grep *)
---

Today: !`date +%Y-%m-%d`
Git repo: !`git rev-parse --is-inside-work-tree 2>/dev/null || echo "no"`
Uncommitted changes: !`git status --porcelain 2>/dev/null | wc -l`
Previous debloat reports: !`ls -1dt audit/*-debloat-*/ 2>/dev/null | head -5 || true`
Gate named by the project: !`grep -nE 'cargo +(xtask|clippy|test|nextest)' CLAUDE.md 2>/dev/null | head -6 || true`
Cargo workspace: !`ls Cargo.toml 2>/dev/null || echo "no Cargo.toml in this directory"`

If there is no `Cargo.toml` here, stop and say this skill works on Rust workspaces from their root.

Reports go under `audit/`, which must not show up as a change to the tree. Check `git check-ignore -q audit/x`; if it is not ignored, append the line `/audit/` to `.git/info/exclude` (local to this clone, not committed) and tell the user.

Spawn the `debloat-auditor` sub-agent with the Agent tool (`subagent_type: a3mc-debloat:debloat-auditor`) for the scope below. Wait for it to finish. This skill changes no source file.

**Scope:** $ARGUMENTS

Scope forms:

- A crate, module path, directory, or file: that code. References are still searched across the whole workspace.
- `workspace`: every crate. For a workspace over roughly 3000 lines, tell the user the audit will prioritize by expected lines removed and suggest one crate at a time.
- `diff`: the uncommitted changes. `diff <base>`: `git diff <base>...HEAD`. Use these to check what a recent change added.
- A trailing focus word limits the candidate categories: `dead` (FILE, DEAD), `deps` (DEP), `abstractions` (ABS, DUP), `defensive` (DEF), `comments` (DOC), `tests` (TEST), `files` (FILE).
- Empty: ask the user what to audit. Do not spawn with an empty scope.

Prompt to hand the sub-agent (it does not see this conversation):

1. The resolved scope as an explicit file or module list, the scope form, and the focus if any.
2. Today's date from above and the slug to use.
3. Constraints the user stated: areas to skip, items known to be kept on purpose, external consumers of a crate, platforms or features the gate does not build.
4. The gate commands: the lint gate and the test command. Use the ones the project names above (for example `cargo xtask lint-prod` and `cargo test --workspace`); otherwise `cargo clippy --workspace --all-targets --locked -- -D warnings` and `cargo test --workspace`.
5. The instruction to follow its own definition phase by phase and to return `REPORT PATH: <path>` followed by the complete report as text.

When the sub-agent returns:

- Persist the report: write everything after the `REPORT PATH:` line, unchanged, to that path with the Write tool. If the path exists, append `-2`, `-3` to the folder name.
- Relay the Status line, the Summary table, and the Candidate Pack verbatim. Do not paste the full report.
- Relay every `DECIDE` question and ask the user to answer. Answers are passed to `/a3mc-debloat:apply` as `ID: <decision>`.
- The audit covers comments and stale documentation, not the wording of README and other docs. Say so in one line and name the command for that: `/a3mc-debloat:prose check docs`.
- Suggest the next step: `/a3mc-debloat:apply <report path>` for all `REMOVE` candidates, `/a3mc-debloat:apply <report path> <ID,ID>` for a subset, `/a3mc-debloat:apply <report path> simplify` to include `SIMPLIFY`. For a first run on a project, suggest the IDs of batch 1 only.
