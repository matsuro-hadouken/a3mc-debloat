# a3mc-debloat

A Claude Code plugin for Rust projects. It finds what a project does not need, removes it with every step checked by the build and the tests, and loads rules that keep new bloat from being written.

A personal tool, shared as it is. Use it, change it, or take parts of it as you see fit.

## Install

```
/plugin marketplace add matsuro-hadouken/a3mc-debloat
/plugin install a3mc-debloat@a3mc
```

Needs Claude Code 2.1.275 or later, `git`, `cargo`, and `jq` or `python3`.
Update: `/plugin marketplace update a3mc`, then `/reload-plugins`.

## Commands

Run from the workspace root.

| Command | What it does |
|---|---|
| `/a3mc-debloat:audit <scope>` | Reports what can go. Changes nothing. |
| `/a3mc-debloat:apply <report> [IDs]` | Removes reported items in checked batches. Never commits. |
| `/a3mc-debloat:prose [check\|rewrite] <target>` | Reports or removes padding, praise, and filler in README, docs, comments, and commit messages. |

Scope: a crate, a path, `workspace`, or `diff` (uncommitted changes).

## Typical use

```
/a3mc-debloat:audit crates/my-crate
```

The report lands in `audit/`. Each item has an ID and a verdict:

- `REMOVE`: unused, proven by ten checks.
- `SIMPLIFY`: used, removable by a restructuring that keeps behavior. Opt-in.
- `DECIDE`: removal changes behavior. Needs your answer.
- `KEEP`: a use was found.

Commit your work, then:

```
/a3mc-debloat:apply audit/<report-folder> DEAD-01,FILE-01
```

Review `git diff` and commit. `git restore .` discards the run.

## Safety

- The audit cannot edit files.
- `apply` needs a committed tree, formatted code, and a passing lint and test run.
- After each batch: format, build, lint, tests, and a test-count comparison.
- A failing batch is restored and the tree is verified by hash.
- The plugin makes no network calls of its own and reads nothing outside the project. Cargo may fetch dependencies, as in any build.

The gate is the lint and test commands named in the project's `CLAUDE.md`; otherwise `cargo clippy -D warnings` and `cargo test`.

## Rules

In Rust projects the plugin loads a set of rules at session start: no unrequested scope, no single-use abstraction, no defensive leftovers, no change-narrating comments, no stray files. See `plugins/a3mc-debloat/rules/rules.md`.

The rules include a writing section for README, docs, comments, commit messages, and replies: facts only, no praise, marketing, or filler words, no emoji. Nothing is scanned automatically. Text is checked on demand:

```
/a3mc-debloat:prose check README.md
/a3mc-debloat:prose check workspace
/a3mc-debloat:prose check commits main..HEAD
```

Targets: a file, a directory, `docs`, `workspace`, `diff`, `commits <rev or range>`. `rewrite` in place of `check` edits the files. The word lists are in `plugins/a3mc-debloat/skills/prose/references/wordlist.tsv`. English only.

## Credits

Partly inspired by [codex-code-rot-cleaner](https://github.com/Kappaemme-git/codex-code-rot-cleaner), [ub-mode](https://github.com/unclebob/ub-mode), [avoid-ai-writing](https://github.com/conorbronsdon/avoid-ai-writing), and [anti-slop](https://github.com/miqdadbadjuber/anti-slop). Details in [`NOTICE`](https://github.com/matsuro-hadouken/a3mc-debloat/blob/main/NOTICE).

## License

MIT. See [`LICENSE`](https://github.com/matsuro-hadouken/a3mc-debloat/blob/main/LICENSE).
