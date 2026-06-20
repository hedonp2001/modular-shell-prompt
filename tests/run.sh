#!/usr/bin/env bash
# Test harness: syntax, config validity, and segment behaviour.
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

pass() { printf 'ok - %s\n' "$1"; }
fail() { printf 'not ok - %s\n' "$1"; failures=$((failures + 1)); }

check_syntax() {
  local file
  while IFS= read -r file; do
    if bash -n "$file"; then
      pass "syntax ${file#"$ROOT"/}"
    else
      fail "syntax ${file#"$ROOT"/}"
    fi
  done < <(find "$ROOT" \( -name '*.sh' -o -name '.bashrc' \) -type f | sort)
}

check_config() {
  if python3 - "$ROOT/prompt/config.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
assert isinstance(data.get("separator"), str)
assert data.get("color") in {"0", "1"}
PY
  then
    pass "config.json parses"
  else
    fail "config.json parses"
  fi
}

check_exit_segment() {
  (
    # shellcheck source=/dev/null
    . "$ROOT/prompt/core.sh"
    # shellcheck source=/dev/null
    . "$ROOT/prompt/segments/exit_code.sh"
    PROMPT_COLOR=0
    PROMPT_LAST_STATUS=0
    [ -z "$(prompt_segment_exit_code)" ] || exit 1
    PROMPT_LAST_STATUS=2
    [ "$(prompt_segment_exit_code)" = "[2]" ] || exit 1
  ) && pass "exit_code segment" || fail "exit_code segment"
}

check_git_segment() {
  if ! command -v git >/dev/null 2>&1; then
    pass "git segment skipped"
    return
  fi
  local tmp
  tmp="$(mktemp -d)"
  (
    cd "$tmp" || exit 1
    git init -q .
    # shellcheck source=/dev/null
    . "$ROOT/prompt/core.sh"
    # shellcheck source=/dev/null
    . "$ROOT/prompt/segments/git.sh"
    PROMPT_COLOR=0
    local branch
    branch="$(prompt_git_branch)"
    [ -n "$branch" ] || exit 1
    case "$(prompt_segment_git)" in
      "$branch"*) exit 0 ;;
      *) exit 1 ;;
    esac
  ) && pass "git segment" || fail "git segment"
  rm -rf "$tmp"
}

check_syntax
check_config
check_exit_segment
check_git_segment

if [ "$failures" -ne 0 ]; then
  printf '%s check(s) failed\n' "$failures"
  exit 1
fi
printf 'all checks passed\n'
