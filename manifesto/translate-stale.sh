#!/usr/bin/env bash
# Re-translate only the stale keys of each translation (AK TG #30469).
#
# A key is stale when en.json's text no longer matches the hash stored in the
# locale's `sourceHashes` (see build.js). Per stale language, in parallel:
#   1. a headless Claude translates just those keys (manifesto/i18n/translate.md,
#      incl. the Ukrainian and Japanese skills);
#   2. a fresh headless Claude back-translates them (manifesto/i18n/backcheck.md);
#      on FIX it goes back to step 1 with the findings, max 3 rounds;
#   3. only on VERDICT: CLEAN are the keys stamped (build.js --stamp <lang> <keys>).
# Exits 1 if any language is still stale. Logs: manifesto/i18n/logs/ (gitignored).
#
#   manifesto/translate-stale.sh            all stale languages
#   manifesto/translate-stale.sh de uk      only these
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:/usr/bin:/bin:$PATH"
LOGS=manifesto/i18n/logs; mkdir -p "$LOGS"
# Only main Aidy may run the Telegram plugin (~/.claude/CLAUDE.md, AK #23004).
NO_TG='{"enabledPlugins": {"telegram@claude-plugins-official": false}}'
JOBS=${JOBS:-5}

one() {
  local lang=$1 keys round findings="" log="$LOGS/$1.log"
  keys=$(node manifesto/build.js --stale --json | node -e "const s=JSON.parse(require('fs').readFileSync(0,'utf8'));console.log((s['$lang']||[]).join(' '))")
  [ -z "$keys" ] && { echo "$lang: up to date"; return 0; }
  : > "$log"
  for round in 1 2 3; do
    claude -p --settings "$NO_TG" --permission-mode acceptEdits \
      --allowedTools "Read,Edit,Write,Grep,Glob,Bash(node manifesto/build.js:*),Bash(python3:*)" -- \
      "Read manifesto/i18n/translate.md and follow it. Language: $lang. Translate ONLY these keys of manifesto/content/$lang.json from manifesto/content/en.json (other keys stay as they are): $keys
${findings:+A reviewer back-translated your previous version and asked for these fixes; apply the ones that are right:
$findings}
Reply with one line per key: key · new text." < /dev/null >> "$log" 2>&1
    findings=$(claude -p --settings "$NO_TG" --allowedTools "Read,Grep,Glob" -- \
      "Read manifesto/i18n/backcheck.md and follow it. Language: $lang. Keys to check: $keys" < /dev/null 2>&1)
    printf '\n--- backcheck round %s ---\n%s\n' "$round" "$findings" >> "$log"
    if grep -q 'VERDICT: CLEAN' <<<"$findings"; then
      # shellcheck disable=SC2086
      node manifesto/build.js --stamp "$lang" $keys >> "$log"
      echo "$lang: ${keys// /, } — translated, back-check clean (round $round), stamped"
      return 0
    fi
  done
  echo "✘ $lang: back-check not clean after 3 rounds — see $log"; return 1
}
export -f one; export LOGS NO_TG

if [ $# -gt 0 ]; then LANGS_TODO="$*"
else LANGS_TODO=$(node manifesto/build.js --stale --json | node -e "console.log(Object.keys(JSON.parse(require('fs').readFileSync(0,'utf8'))).join(' '))"); fi
[ -z "$LANGS_TODO" ] && { echo "translations: nothing stale"; exit 0; }
echo "stale: $LANGS_TODO"
# shellcheck disable=SC2086
printf '%s\n' $LANGS_TODO | xargs -P "$JOBS" -I{} bash -c 'one {}'
node manifesto/build.js >/dev/null 2>&1 && node manifesto/build.js --stale >/dev/null && echo "✓ translations up to date" && exit 0
echo "✘ still stale:"; node manifesto/build.js --stale; exit 1
