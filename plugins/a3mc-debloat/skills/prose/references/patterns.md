# Pattern Catalog

Patterns for technical writing: comments, doc comments, README and design docs, commit messages, reports. Each entry gives the pattern, the fix, and what does not count. Quoted phrases are examples of the pattern, not text to use.

Severity: **A** makes the text wrong or exposes how it was produced; fix always. **B** adds words without information; fix before publishing. **C** is shape and formatting; fix in a full pass.

## A. Residue and false statements

**A1. Assistant residue.** Openers and closers from a chat reply left in a document: "Certainly", "Here is the updated", "I hope this helps", "Let me know if", "Great question", "As an AI", "as of my last update". Reasoning left in the text: "Let me think", "Step-by-step:", "Wait,". Fix: delete.

**A2. Unfilled placeholders and tool markup.** `[TODO: add details]`, `<!-- add citation -->`, `[citation needed]`, `XXX`, `lorem ipsum`, citation tokens (`oaicite`, `turn0search1`, source markers in U+3010/U+3011 brackets), tracking parameters on links (`utm_source=chatgpt.com`, `utm_source=openai`). Fix: delete markup and tracking parameters; report a placeholder as a gap, do not fill it.

**A3. Change narration.** Comments or docs that describe an edit instead of the present state: "now uses", "no longer", "was updated to", "previously", "new:", "fixed", "refactored to", "as requested", "this replaces the old". Fix: state what the code does now, using what the source already says; delete what is only history. Not a finding in changelogs, release notes, migration guides, decision records, and commit messages.

**A4. Unsupported claims.** "Experts recommend", "widely used", "industry standard", "studies show" with no source; a performance or reliability claim with no number. Fix: name the source or the number when the document has it; otherwise report the gap and, where the sentence carries nothing else, delete it.

**A5. Stale description.** Text that describes code, flags, files, or commands that no longer exist. Verify with Grep before reporting. Fix in rewrite mode only when the current behavior is visible in the source; otherwise report.

## B. Padding and inflation

**B1. Filler.** "It is important to note that", "it's worth noting", "notably", "in order to" (to), "due to the fact that" (because), "in terms of", "when it comes to", "the reality is", "at the end of the day", "basically", "essentially", "actually" used for emphasis. Fix: delete; the sentence stands without it. Keep "actually" where it marks a stated expectation that turned out false.

**B2. Signposting.** Sentences that announce content instead of giving it: "This section describes", "Let's take a look at", "Let's dive in", "Below you will find", "Here's what you need to know", "As mentioned above". Fix: delete and start with the content. Keep a cross-reference that names a target ("see `retry_policy.rs`").

**B3. Echo.** A paragraph that restates its heading; an intro sentence that restates the list under it; a closing "In summary", "Overall", "In conclusion" that repeats the section; a doc comment that repeats the item's name and signature. Fix: delete the restatement.

**B4. Inflation.** Claims of importance or quality in place of a fact: "plays a crucial role", "a key component", "a significant improvement", "seamless integration", "highly optimized", "cutting-edge". Fix: state the fact the document supports (what it does, the measured number); otherwise delete the qualifier.

**B5. Tack-on clauses.** A trailing `-ing` clause that adds a benefit nobody measured: ", ensuring reliability", ", improving maintainability", ", making it easier to extend". Fix: delete the clause, or state the mechanism if the source gives one.

**B6. Hedge stacks.** "could potentially", "may possibly", "might be able to", "generally tends to". Fix: keep one qualifier. A single hedge that states real uncertainty or a condition stays.

**B7. Generic closers.** "This lays the foundation for future work", "the possibilities are endless", "only time will tell". Fix: delete.

**B8. Vague quantity.** "a number of", "various", "several different", "a wide range of", "multiple" where the count is known. Fix: give the count or list the items when the source has them.

**B9. Announced candor and emphasis.** "To be clear", "to be honest", "frankly", "make no mistake", "the key insight is", "crucially". Fix: delete the frame, keep the statement.

## C. Structure and formatting

**C1. Negative parallelism.** "It's not X, it's Y", "This isn't about X. It's about Y", "not just X but Y". Fix: state Y. Keep a literal correction of a real misreading ("it is not a timeout, it is a refused connection").

**C2. Triads.** Lists of three adjectives or three abstract nouns chosen for rhythm: "fast, reliable, and secure". Fix: keep the items the document supports. Three real items stay three.

**C3. Staged reveals.** Self-answered questions ("The result?", "Why does this matter?"), a colon before a punchline, one-line paragraphs for effect, runs of sentence fragments. Fix: join into a plain statement.

**C4. Synonym cycling.** One thing named three ways in one section ("the queue", "the buffer", "the pipeline"). In technical text this is an error: the reader assumes three things. Fix: one term per concept. Different components keep different names.

**C5. Inflated verbs and false agents.** "serves as", "acts as", "functions as", "boasts", "features" where "is" or "has" is meant; a document or module given intent ("this module strives to", "the code wants to"). Fix: "is", "has", or name the real actor.

**C6. Emphasis formatting.** Bold scattered through prose, bold on every list lead-in, capitals for emphasis, emoji, decorative rules. Fix: remove the formatting. Keep bold on a defined term at first use and on warnings the reader must not miss.

**C7. List abuse.** An argument cut into bullets; bullets of bare noun phrases with no verb; every bullet in the form "**Label:** sentence"; a numbered list where order means nothing. Report in check mode. Convert to prose only when the user asked for restructuring. Steps, parameters, options, and comparisons stay lists.

**C8. Heading abuse.** A heading over one short paragraph; title case on every heading; template sections with nothing specific in them ("Overview", "Introduction", "Key Features", "Key Takeaways", "Conclusion", "Final Thoughts"). Report; restructure only on request.

**C9. Dash and transition clusters.** Several em dashes in one paragraph; consecutive sentences opening with "Moreover", "Furthermore", "Additionally", "However". Fix: commas, periods, or "and"; delete the transition where the link is evident. One instance is not a finding.

**C10. Uniform rhythm.** Every paragraph the same length and shape, each ending on a short summarizing sentence. Fix: delete the summarizing sentences (B3). Do not vary length for its own sake.

**C11. Non-ASCII typography.** Curly quotes, em and en dashes, the ellipsis character, arrows, non-breaking spaces, and invisible characters (zero-width space and joiner, byte-order mark, soft hyphen, bidirectional controls). Find them with Grep and the pattern `[^\x00-\x7F]`. Fix: the ASCII equivalent; delete invisible characters. Not a finding: symbols the project's rules permit, text in another language, proper names, and a document whose house style uses typographic punctuation throughout.

**C12. Nominalization and missing actor.** "perform an analysis of" (analyze), "make a determination" (determine), "provides support for" (supports); passive sentences that hide who acts where the actor is known ("the request is validated" when the reader needs to know by what). Fix: the verb, and the actor when the source names it.

## Word lists

**Flag each match** (replace with the plain word in parentheses, or delete):

delve (look at), leverage as a verb (use), utilize (use), harness (use), seamless, robust, comprehensive, cutting-edge, state-of-the-art, best-in-class, world-class, game-changing, pivotal, crucial, vital, meticulous, holistic, synergy, paradigm, landscape as a metaphor, ecosystem as a metaphor, realm, tapestry, testament to (shows), underscores (shows), showcases (shows), streamline (simplify), empower (let), elevate (improve), unlock, unleash, foster, facilitate (allow), embark (start), commence (start), plethora, myriad (many), at its core, deep dive, best practices.

**Flag in clusters only** (two or more in one paragraph): significant, effective, efficient, innovative, sophisticated, powerful, flexible, scalable, dynamic, intuitive, essential, critical, various, overall, ensure, enhance, optimize, key as an adjective.

Not findings: a term of art in its technical sense ("robust estimator", "critical section", "key" in a map, "dynamic dispatch", "ecosystem" naming the crates.io ecosystem), any word inside code, a quotation, or an identifier.

## Code comments

Delete:

- A comment that repeats the next line or the declaration: `// Initialize count` above `let count = 0`, `// User struct` above `struct User`.
- Step narration: `// Step 1: validate input`, `// First`, `// Next`, `// Finally`.
- Category labels with no fact: `// Main logic`, `// Helper function`, `// Error handling`, `// Note: this is important`.
- Banners and separators built from repeated characters or capitals.
- End markers: `} // end if`, `// end of function`.
- A `TODO` with no task: `// TODO: improve this`, `// Add more validation`.
- Commented-out code.
- Doc comments that echo the signature: `/// Returns the name.` on `fn name(&self) -> &str`.

Shorten:

- A paragraph around a one-line fact. Keep the constraint (the platform trap, the protocol rule, the invariant, the cost); drop the history, the issue number, and the chain of reasoning. One line, two when the second carries a second fact.

Keep, at any length the facts need:

- The reason for a non-obvious choice, an invariant, a unit, a concurrency or ordering requirement, a protocol or API contract, a workaround and what it works around, a security or performance constraint, license text.

## Commit messages

- Subject states the change in the imperative, without "This commit", emoji, or a trailing period.
- Body states why and how it was verified. Not a file-by-file list of the diff.
- No "various improvements", "minor fixes", "cleanup" as the whole message: name what changed.

## Do not flag

- One instance of a cluster pattern.
- Plain, dry, or formal prose with none of the patterns above. Dry is not a defect.
- Regular grammar and punctuation.
- A necessary hedge, a real three-item list, a literal correction.
- Text being quoted or discussed, including the examples in this file.
- Text in another language: these patterns are for English.
