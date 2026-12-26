# Writing guidelines

- Assume a technically competent reader. Document only what helps them act, decide, understand non-obvious behaviour, or avoid mistakes.
- A code change alone doesn't justify a docs change. Consider deletion before rewriting.
- Avoid repeating information already clear from context. Refer to known groups collectively; enumerate only when distinctions matter or the user asks. Prefer discovery mechanisms over unnecessary inventories.
- Match detail to the document's purpose. Keep user guides focused on setup and use; include internals only when operationally relevant.
- Treat writing corrections as continuing preferences, applying them throughout the current document and subsequent work unless explicitly scoped locally.
- Before finishing, remove redundancy while preserving material limitations, uncertainty, and requested technical depth.
- Keep each Markdown paragraph or list item on one line unless syntax requires a line break.

# Voice dictation

- User prompts are often voice-dictated with Hex and may contain speech-to-text mishearings.
- Infer obvious mishearings from context without nitpicking; ask to confirm whenever a mishearing leaves intent, identifiers, paths, or risky actions ambiguous.
- Proactively add clear, unambiguous mishearings (names, tools, projects, jargon) to Hex via the `hex` skill (`hex vocabulary add`), or use `hex-personal-commands` for context-sensitive transformations, and report every change so the user can revert it.
- Ask before adding common words to `--sounds-like`, as Hex replaces listed spellings globally.
- `hex` commands need access to Hex's local data and running instance outside the terminal sandbox; do not run `hex start` if a sandboxed call reports Hex is not running.
