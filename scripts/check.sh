#!/usr/bin/env bash
# check.sh: build (never activate) the lhh configuration and show what a
# switch would change. Safe any time; nothing on the system is modified.
#
#   ./scripts/check.sh
#   # happy with the diff?  ->  sudo darwin-rebuild switch --flake .#lhh
#
# Full output: .claude/state/check.txt and .claude/state/build.log
set -uo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO/.claude/state"
mkdir -p "$OUT"
cd "$REPO" || exit 1
HOST="${1:-lhh}"

{
  echo "check: $(date '+%Y-%m-%d %H:%M:%S %z')  host=$HOST"
  echo "git:   $(git rev-parse --short HEAD), $(git status --porcelain | wc -l | tr -d ' ') uncommitted path(s)"

  # Flakes only see files git knows about; a new module that isn't added is silently missing.
  untracked=$(git ls-files --others --exclude-standard)
  if [ -n "$untracked" ]; then
    echo
    echo "NOTE: untracked files are invisible to the flake until 'git add':"
    printf '%s\n' "$untracked" | sed 's/^/    /'
  fi

  # The repo is public: stop before building if a staged change looks like a secret.
  echo
  echo "== secrets scan (staged changes)"
  if command -v gitleaks >/dev/null; then
    if ! gitleaks git --pre-commit --staged --redact --no-banner . 2>&1; then
      echo
      echo "STOP: gitleaks found what looks like a secret in the staged changes. Unstage it"
      echo "(git restore --staged <file>) and keep it out of the repo, or encrypt it with sops."
      exit 1
    fi
  else
    echo "(gitleaks not installed yet; it arrives with the next rebuild)"
  fi

  echo
  echo "== build .#darwinConfigurations.$HOST.system"
  start=$(date +%s)
  nix build ".#darwinConfigurations.$HOST.system" \
    --out-link "$OUT/result" --show-trace >"$OUT/build.log" 2>&1
  rc=$?
  echo "took $(($(date +%s) - start))s, exit $rc"

  echo
  echo "== warnings"
  grep -iE '^(warning|evaluation warning|trace: warning)' "$OUT/build.log" | sort -u || echo "(none)"

  if [ $rc -ne 0 ]; then
    echo
    echo "== BUILD FAILED (last 40 lines of build.log)"
    tail -n 40 "$OUT/build.log"
    exit $rc
  fi

  echo
  echo "== what a switch would change (current system -> this build)"
  nix store diff-closures /run/current-system "$OUT/result"
  echo
  echo "closure size: $(nix path-info -S "$OUT/result" | awk '{printf "%.1f GiB", $2/1024/1024/1024}')"
  echo
  echo "OK. To apply:  sudo darwin-rebuild switch --flake .#$HOST"
} 2>&1 | tee "$OUT/check.txt"
