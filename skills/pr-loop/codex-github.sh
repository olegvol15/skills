#!/usr/bin/env bash
# Codex code review on GitHub, for pr-loop.
#   codex-github.sh ask PR            comment "@codex review" unless Codex already reviewed the head commit
#   codex-github.sh wait PR [MINUTES] wait until Codex finished reviewing the PR's head commit; prints its
#                                     findings or CLEAN; exit 2 when it didn't finish in time (default 20)
set -uo pipefail

REPO="$(gh repo view --json nameWithOwner -q .nameWithOwner)" || exit 1
IS_CODEX='(.user.login == "chatgpt-codex-connector[bot]" and .user.type == "Bot")'

head_sha() { gh pr view "$1" --json headRefOid -q .headRefOid 2>/dev/null; }
# --paginate prints one JSON array per page: always slurp the pages into one.
all() { gh api --paginate "$1" 2>/dev/null | jq -s 'add // []'; }
review_of() { # pr sha → id of Codex's latest review of that commit
  all "repos/$REPO/pulls/$1/reviews" | jq -r "[.[] | select($IS_CODEX and .commit_id == \"$2\")] | last | .id // empty"
}

ask() {
  local pr=$1 sha
  sha="$(head_sha "$pr")" || exit 1
  if [[ -n $(review_of "$pr" "$sha") ]] ||
    [[ -n $(review_state "$pr" | jq -r --arg s "$sha" 'select(.commit_sha == $s) | .status // empty') ]]; then
    echo "Codex already has $sha"
    return
  fi
  gh pr comment "$pr" --body "@codex review" >/dev/null 2>&1 && echo "asked Codex to review $sha"
}

# Codex keeps one summary comment per PR up to date; it holds the review state
# as JSON: {"code_review": {"commit_sha", "status", "has_any_findings", ...}}.
review_state() {
  all "repos/$REPO/issues/$1/comments" |
    jq -r "[.[] | select($IS_CODEX and (.body | contains(\"codex-review-state:v1\")))] | last | .body // empty" |
    sed -n 's/.*codex-review-state:v1 \({.*}\) -->.*/\1/p' | jq -c '.code_review // empty'
}

wait_for() {
  local pr=$1 minutes=${2:-20} i sha state status review body findings failed=0
  sha="$(head_sha "$pr")" || exit 1
  for ((i = 0; i < minutes * 3; i++)); do
    if ! state="$(review_state "$pr")"; then
      ((++failed >= 3)) && { echo "can't read Codex's review state from GitHub" >&2; return 1; }
      sleep 20
      continue
    fi
    status="$(jq -r --arg s "$sha" 'select(.commit_sha == $s) | .status // empty' <<< "$state")"
    case $status in
      "" | running | queued | pending | in_progress) ;;
      *)
        if [[ $(jq -r '.has_any_findings' <<< "$state") == false ]]; then
          echo "# Codex review of $sha: CLEAN (no findings)"
          return 0
        fi
        if ! review="$(review_of "$pr" "$sha")"; then
          ((++failed >= 3)) && { echo "can't read Codex's reviews from GitHub" >&2; return 1; }
          sleep 20
          continue
        fi
        if [[ -n $review ]]; then
          if ! body="$(gh api "repos/$REPO/pulls/$pr/reviews/$review" -q .body 2>/dev/null)" ||
            ! findings="$(gh api --paginate "repos/$REPO/pulls/$pr/reviews/$review/comments" 2>/dev/null | jq -rs 'add // [] |
              .[] | "\n## Finding (comment \(.id)) — \(.path):\(.line // .original_line // .start_line // "file")\n\(.body)"')"; then
            echo "couldn't fetch Codex's review $review" >&2
            return 1
          fi
          printf '# Codex review of %s: findings\n%s\n%s\n' "$sha" "$body" "$findings"
          return 0
        fi
        if ((i % 9 == 8)); then echo "Codex finished ($status) but its review isn't visible yet: $state" >&2; fi
        ;;
    esac
    failed=0
    sleep 20
  done
  echo "no finished Codex review of $sha in $minutes minutes (last state: ${state:-none})"
  return 2
}

case ${1:-} in
  ask) ask "$2" ;;
  wait) wait_for "$2" "${3:-}" ;;
  *) sed -n '2,7p' "$0"; exit 1 ;;
esac
