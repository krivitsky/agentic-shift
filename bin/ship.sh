#!/usr/bin/env bash
# Ship to agenticshift.org: push main, watch the Vercel deploy to live, time it,
# then add the pages this push changed to the central Google indexing queue
# (~/.claude/CLAUDE.md § Google indexing, AK 2026-12-04). Never requests indexing itself.
# Before pushing, stale translations are re-translated (manifesto/translate-stale.sh).
#
#   bin/ship.sh                  push + watch + queue
#   bin/ship.sh --queue-only A B queue the pages changed between commits A..B (no push)
#
# Changed page → URL: public/index.html → /, public/<x>/index.html → /<x>/ (or /<x> when the
# sitemap lists it without a slash), public/<x>.html → /<x>. Only URLs listed in
# public/sitemap.xml are queued, so the hidden /vN pages, decks and .md files never are.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
ORIGIN=https://agenticshift.org
QUEUE="$HOME/src/aidy/cron/bin/gsc-queue.py"
REPO=krivitsky/agentic-shift

changed_urls() { # $1..$2 → sitemap URLs whose page changed
  local sitemap; sitemap=$(grep -o '<loc>[^<]*' public/sitemap.xml | sed 's/<loc>//')
  git diff --name-only "$1" "$2" -- 'public/*.html' | while read -r f; do
    p=${f#public/}; p=${p%index.html}; p=${p%.html}
    for u in "$ORIGIN/$p" "$ORIGIN/${p%/}"; do
      grep -qxF "$u" <<<"$sitemap" && { echo "$u"; break; }
    done
  done | sort -u
}

queue() { # $1..$2
  local urls; urls=$(changed_urls "$1" "$2")
  [ -z "$urls" ] && { echo "indexing queue: no sitemap page changed"; return; }
  local first=() rest=()
  while read -r u; do
    code=$(curl -s -o /dev/null -w '%{http_code}' "$u?v=$(date +%s)")
    [ "$code" = 200 ] || { echo "✘ $u answered $code — not queued"; continue; }
    case "$u" in "$ORIGIN/"|"$ORIGIN/munich") first+=("$u") ;; *) rest+=("$u") ;; esac
  done <<<"$urls"
  [ ${#first[@]} -gt 0 ] && python3 "$QUEUE" add --first --note agentic-shift "${first[@]}"
  [ ${#rest[@]} -gt 0 ] && python3 "$QUEUE" add --note agentic-shift "${rest[@]}"
  echo "queued for indexing: ${first[*]:-} ${rest[*]:-}"
}

if [ "${1:-}" = --queue-only ]; then queue "$2" "$3"; exit; fi

# English changed → translations first (AK TG #30469): re-translate the stale
# keys, back-check, stamp, rebuild and commit, so the pre-push gate can pass.
if ! node manifesto/build.js --stale >/dev/null; then
  echo "translations stale:"; node manifesto/build.js --stale | cut -c1-200
  manifesto/translate-stale.sh || { echo "✘ translations not updated — nothing pushed"; exit 1; }
  node manifesto/build.js >/dev/null || { echo "✘ build red after translating"; exit 1; }
  git add manifesto/content public && git commit -qm "Translations: stale keys re-translated and back-checked (manifesto/translate-stale.sh)

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
fi

BASE=$(git rev-parse '@{u}')
T0=$(date +%s)
git push origin main   # runs the .githooks/pre-push gate; never bypass
SHA=$(git rev-parse HEAD)
[ "$SHA" = "$BASE" ] && { echo "nothing to push"; exit 0; }

for _ in $(seq 1 60); do
  state=$(gh api "repos/$REPO/commits/$SHA/status" --jq .state)
  [ "$state" != pending ] && break
  sleep 5
done
gh api "repos/$REPO/commits/$SHA/status" --jq '.state, (.statuses[] | "  \(.state)  \(.context)  \(.target_url)")'
checks=$(gh api "repos/$REPO/commits/$SHA/check-runs" --jq '.check_runs[] | "  \(.name): \(.status)/\(.conclusion)"')
echo "${checks:-  check-runs: none (no Actions configured)}"
[ "$state" = success ] || { echo "✘ deploy $state — nothing queued"; exit 1; }
echo "push → Vercel success: $(( $(date +%s) - T0 ))s"
queue "$BASE" "$SHA"
