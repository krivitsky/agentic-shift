#!/usr/bin/env bash
# Deploy agenticshift.org — run ONLY when Alexey says "deploy" (AK 2026-12-12/13: production waits for his word).
# Prebuilt since 2026-12-13: Git-triggered Vercel deploys are disabled on the project, so a push to main deploys nothing.
# This script: re-translate stale keys → push main (the .githooks/pre-push gate runs) → `vercel pull` (settings) →
# `vercel build --prod` locally → `vercel deploy --prebuilt --prod` → wait until agenticshift.org serves that deployment →
# browser smoke (~/src/aidy/cron/bin/site-smoke.mjs: 200, title, console, images, nav) → add the pages changed since
# the last production deploy to the central Google indexing queue (~/.claude/CLAUDE.md § Google indexing). Never creates
# a Vercel preview: reviews run locally (npx serve public, on the Mac mini IP), production only via this script.
#
#   bin/ship.sh                  push + build + deploy + live check + smoke + queue
#   bin/ship.sh --queue-only A B queue the pages changed between commits A..B (no push, no deploy)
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

[ "$(git branch --show-current)" = main ] || { echo "✘ not on main"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "✘ uncommitted changes — commit or revert first (the build must equal HEAD)"; exit 1; }
T0=$(date +%s)
git push origin main   # runs the .githooks/pre-push gate; never bypass
SHA=$(git rev-parse HEAD)
[ "$SHA" = "$(git rev-parse origin/main)" ] || { echo "✘ HEAD is not on origin/main"; exit 1; }
# the commit production serves now = the base for the indexing queue (CLI deploys carry githubCommitSha too)
BASE=$(vercel api "/v6/deployments?projectId=agentic-shift&target=production&state=READY&limit=1" --raw 2>/dev/null \
  | python3 -c "import json,sys; d=json.load(sys.stdin)['deployments']; print(d[0]['meta'].get('githubCommitSha','') if d else '')" || true)
git cat-file -e "${BASE:-x}^{commit}" 2>/dev/null || BASE=$(git rev-parse "$SHA~1")
[ "$BASE" = "$SHA" ] && echo "production already serves ${SHA:0:7} — deploying again anyway"

vercel pull --yes --environment=production >/dev/null || { echo "✘ vercel pull failed"; exit 1; }
vercel build --prod --yes >/dev/null || { echo "✘ vercel build failed — nothing deployed"; exit 1; }
B=$(date +%s)
OUT=$(vercel deploy --prebuilt --prod --yes 2>&1) || { echo "$OUT" | tail -15; echo "✘ deploy failed"; exit 1; }
URL=$(echo "$OUT" | grep -oE 'https://agentic-shift-[a-z0-9-]+\.vercel\.app' | head -1 || true)
[ -n "$URL" ] || { echo "$OUT" | tail -15; echo "✘ no deployment URL in the deploy output"; exit 1; }
ID=$(vercel api "/v13/deployments/${URL#https://}" --raw 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin).get('id',''))")
[ -n "$ID" ] || { echo "✘ could not read the deployment id of $URL — check it by hand (vercel inspect $URL)"; exit 1; }
echo "deployed: $URL (push+gate+build $((B - T0))s, upload $(( $(date +%s) - B ))s)"

# live = the custom domain serves this deployment (a byte compare of one file passes at once when that file did not change)
i=0
until [ "$(vercel api "/v13/deployments/agenticshift.org" --raw 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin).get('id',''))")" = "$ID" ]; do
  i=$((i + 1)); [ $i -gt 40 ] && { echo "✘ agenticshift.org does not serve $ID after 2 min"; exit 1; }; sleep 3
done
echo "live: $ORIGIN — push → live $(( $(date +%s) - T0 ))s"
node "$HOME/src/aidy/cron/bin/site-smoke.mjs" "$ORIGIN" "/=Agentic Shift" /munich /community \
  || { echo "✘ browser smoke failed on production — check now"; exit 1; }
queue "$BASE" "$SHA"
