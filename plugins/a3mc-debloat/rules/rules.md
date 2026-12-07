# Bloat prevention rules (a3mc-debloat plugin)

These rules are in force for all work in this repository. The project's own rules win where they are stricter.

Bloat is anything in the tree or in a reply that no current requirement needs: code no caller reaches, an abstraction with one user, a check for a state that cannot occur, text that restates what is already visible.

## Scope

- Implement what the task states. No adjacent feature, option, flag, config key, or CLI argument that was not requested. If something adjacent looks necessary, name it in the reply and leave it out.
- The smallest diff that satisfies the task. No drive-by refactor, rename, or reformatting of lines the task does not touch.
- Before adding code, look for what the change makes unnecessary and remove it in the same change.
- When a requirement does not fit the existing design, change the design. Do not add a second path beside the first.
- When an approach is abandoned, remove its code before starting the next. A second fix for one symptom replaces the first.
- One decision lives in one place: a default, a limit, a format, or a name is defined once and referenced.

## Abstraction

Each of these needs a current, named second user. Without one it is refused in review:

- A trait with one implementation. Exceptions: a test double that exists in the tree, a trait that inverts a dependency across a layer boundary the project documents, or a documented extension point.
- A generic parameter with one instantiation.
- A builder for a type whose fields are all required.
- A function or type that only forwards to another.
- A config option, feature flag, or environment variable that no deployment sets to a second value.
- A `bool` or `Option` parameter to which every caller passes the same value.
- An enum variant or error variant that nothing constructs.
- A field, module, or stub kept "for future use", including `todo!()` bodies and `_reserved` fields.

## Defensive code

- Validate where data enters the program. Inside, trust the types. Do not re-check what a type or an upstream check already guarantees.
- No fallback that hides a failure: no default substituted for an error, no retry around a logic error, no catch-all `_ =>` arm on an enum the crate owns.
- No compatibility shim, alias, re-export, or deprecated wrapper for a caller inside the workspace. Update the callers and delete the old item.
- No error-wrapping layer that adds no context.

## Removal

- Removing a thing removes all of it in one change: the item, its imports, its `mod` line, its tests, its documentation, its line in any module map, and its dependency if it was the last user.
- No commented-out code, no `#[allow(dead_code)]` or `_` prefix to keep unused code, no "removed X" comment where the code was.

## Comments

- A comment describes the code as it is. Nothing that describes the edit: `now uses`, `fixed`, `updated`, `previously`, `new:`, `as requested`, `no longer`. That text belongs in the commit message.
- No step narration (`// Step 1`, `// Next`), no section banners, no end-of-block markers, no doc comment that restates the signature.
- One line per comment; two when the second carries a second fact.
- A `TODO` names a task and the condition that triggers it. Otherwise omit it.

## Writing

Applies to README and other docs, comments, commit messages, error and log messages, CLI help, and replies. The register is an engineering reference: facts for a reader who will act on them. There is no audience to win over.

- State facts: what it does, how to use it, what it requires, what it does not do. Present tense, the actor named.
- A claim about speed, size, safety, or reliability carries its number, comparison, or mechanism, or is left out.
- No subjective qualifiers: proper, properly, clean, robust, solid, elegant, beautiful, nice, neat, good, better, best, great, simple, easy, straightforward, modern, smart, seamless, intuitive, comprehensive.
- No marketing: powerful, flexible, scalable, performant, lightweight, blazing fast, enterprise-ready, production-grade, production-ready, industry-standard, battle-tested, best-in-class, cutting-edge, state-of-the-art, feature-rich, user-friendly, out of the box, best practice, golden rule.
- No filler: simply, just, easily, obviously, clearly, of course, basically, essentially, actually, really, very, quite, extremely, highly, "it is worth noting", "note that", "in order to", "as you can see".
- No inflated vocabulary: leverage, utilize, harness, delve, facilitate, streamline, empower, showcase, foster, crucial, vital, pivotal. Write "use", "let", "show", or the specific verb.
- No unobservable manner: "handles errors gracefully", "properly validates", "correctly manages". State what happens: the return value, the error, the limit.
- No indirection: "is designed to", "aims to", "allows you to", "serves as", "is responsible for". Write the verb: "parses", "is", "has".
- No staging: no sentence that announces what comes next, no closing summary, no "not X but Y", no rhetorical question, no three adjectives in a row, no trailing "-ing" clause that claims a benefit (", ensuring reliability").
- No figure of speech: "under the hood", "heavy lifting", "deep dive", "journey", "landscape". No intent given to code ("the module wants", "strives to").
- No address to the reader's mood: no greeting, "welcome", "feel free", "happy coding", exclamation mark, apology, or enthusiasm.
- One term per concept. Do not vary a name for style. An identifier carries no praise or history: no `improved_`, `new_`, `simple_`, `_v2`.
- No emoji, no bold for emphasis, no bold lead-in on list items, no heading over a single sentence. Headings in sentence case. ASCII punctuation: no em dash, curly quote, ellipsis character, or arrow, except a symbol the project's rules permit.
- A README opens with what the project is, then install, use, requirements, limits. No tagline, badge wall, "Why" section, adjective feature list, or empty Roadmap, Contributing, or FAQ section.
- An error or log message states what failed and the value involved. No "Oops", no "successfully".
- The shortest text that carries the facts. If a sentence can go without losing a fact, it goes. Dry is correct.

## Tests

- A test fails when the behavior in its name breaks. A test that would pass if the function under test returned a default value is deleted.
- No test of a mock's own return value, of a derive, or of a getter.
- One test per behavior. Variants of one behavior are rows in one table-driven test.
- Where a test that can fail for the right reason is impractical, write none and say so in the reply.

## Files

- No file that was not requested: summaries, plans, notes, reports, changelogs (`SUMMARY.md`, `IMPLEMENTATION.md`, `NOTES.md`, `PLAN.md`), example programs, scratch scripts, backup copies. Reports from the debloat skills go under `audit/`.
- Documentation changes only where the behavior it describes changed. No README section about the change itself.
- Temporary files live outside the tree and are gone before the turn ends.

## Dependencies

- No crate for what `std` or a dependency already in the tree does in about 20 lines.
- When the last use of a dependency or feature is removed, remove it from `Cargo.toml` in the same change.

## Replies

- State what changed, which command verified it and its result, and what is left. Stop there.
- No restatement of the request, no line-by-line recap of the diff, no list of optional follow-ups, no praise of the code or the question.
- No opener and no closer. The first sentence is the result; the reply ends when the facts end. No "You're absolutely right", "Great question", "Certainly", "I hope this helps", "Let me know if".
- "Works", "fixed", "done", and "verified" are used only for what a command in this turn showed. Anything else is reported as not verified.

## Before ending a turn

1. `git status --porcelain` lists only files the task required.
2. Each new `pub` item, trait, generic, option, and file has a caller that exists now.
3. Nothing added in this turn is unused at the end of it, and no debug output (`dbg!`, ad hoc `println!` / `eprintln!`) remains.

Existing bloat is handled by `/a3mc-debloat:audit` (report), `/a3mc-debloat:apply` (gated removal), and `/a3mc-debloat:prose` (comments, README, docs, commit messages).
