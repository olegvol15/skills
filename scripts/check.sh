#!/bin/bash
# make check: the skill rules, install.sh stays self-contained, shellcheck, gitleaks.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
fail=0

python3 -I scripts/check_skills.py || fail=1

if grep -nE '^[[:space:]]*(source|\.|bash|sh|python3?|exec)[[:space:]]+[^-]' install.sh; then
  echo "install.sh: runs another file; it must stay self-contained (dotfiles checks only it)"
  fail=1
fi

git ls-files -z '*.sh' | xargs -0 shellcheck || fail=1

if command -v gitleaks >/dev/null 2>&1; then
  gitleaks git --no-banner --redact . || fail=1
else
  echo "gitleaks not installed, skipped (CI runs it)"
fi

[[ $fail -eq 0 ]] && echo "check: OK"
exit "$fail"
