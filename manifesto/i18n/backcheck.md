# Back-translation check (one language; all keys or the listed keys)

You are a fresh reviewer. Read only; edit nothing.
1. Read manifesto/content/<lang>.json. Back-translate the listed keys (or every string) into literal English, before reading en.json.
2. Read manifesto/content/en.json and compare key by key (shifts matched by `id`).
3. Findings, each: key · type (meaning drift / omission / addition / calque or unnatural / wrong or inconsistent term / typography / grammar) · the text · fix in <lang> · why. Judge as a native professional editor. Also check that terms stay consistent with the rest of the file and the 6 shift pairs stay short and parallel. Personal style preferences are not findings.
4. Last line exactly `VERDICT: CLEAN` or `VERDICT: FIX <n>`.
