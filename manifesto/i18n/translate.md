# Translating agenticshift.org (one language, full or stale keys only)

Used by manifesto/translate-stale.sh (headless) and by sessions by hand.
Repo: /Users/alexey/src/agentic-shift. One checkout: no worktrees, no clones, no git commands that change state.

## Source
`manifesto/content/en.json` is the English source, a gated copy of the live homepage (public/<live>/index.html).
The file to edit is `manifesto/content/<lang>.json`. Change ONLY the keys you were given (all keys for a full pass).
Key paths: `meta.<k>`, `hero.kicker`, `shiftHead`, `ownHead`, `useHead`, `shiftIntro.<i>`, `groups.<i>`, `use.<i>`,
`shifts.<id>.from|to|note`, `shifts.<id>.learnMore.<j>` (shifts are matched by `id`), `foot.<k>`, `ui.<k>`.
Never touch `sourceHashes`; the script stamps them after the check passes.

## Rules
- Mirror en.json's structure: same shift `id`s and `group` indices in the same order, same number of groups, intro, use and learnMore items.
- `hero.headlineLead`/`headlineTail` stay "Agentic"/"Shift". A changed `hero.kicker` needs a re-measure (serve public/, `node manifesto/fit-kicker.mjs <url>`).
- `meta.title`/`ogTitle` = "Agentic Shift — <localized tail>"; descriptions = kicker + localized "The shifts we see in organizations that get real benefit from AI."
- Notes are in the "we" voice. `learnMore` items are inline HTML: keep every `<a …>` tag with identical href/target/rel; translate the link text where natural ("Org Topologies" stays Latin + localized "map"; "PAPE" + localized "guide"; tier names "T2 Plan" etc. stay; "Outcome Agency" stays; "Driving teams" as orgtopologies.com writes it in that language).
- Native professional prose for senior business/tech readers, not a calque. Keep precise meaning (end-to-end, value loop, course-correct, gatekeepers, guardrails, zero distance, empathize/analyze/synthesize firsthand, manager-proxies, democratized technology, amplify, harnesses for AI).
- The language's own typography (quotes, dashes, French spaces before : ; ? !, CJK full-width punctuation).
- Terminology consistent with orgtopologies.com: grep /Users/alexey/src/orgtopologies/site/src/i18n/<lang>/.
- Native-reviewer corrections in manifesto/reviews/<lang>.md (if present) always apply.
- Ukrainian: /Users/alexey/src/scrumua/.claude/skills/scrumua-blog/ukrainian.md (shared rules + §8), and run /Users/alexey/src/scrumua/.claude/skills/scrumua-blog/ukrainian/check.py on the changed text.
- Japanese: /Users/alexey/src/aidy/.claude/skills/ot-natural-japanese/SKILL.md, quick mode + its lint script.

## Check
`node manifesto/build.js`: your language must not appear under TRANSLATION DRIFT except as STALE (stamping clears that).
