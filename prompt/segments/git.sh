# shellcheck shell=bash
# Git segment: current branch name with a trailing marker when dirty.

prompt_git_branch() {
  command -v git >/dev/null 2>&1 || return 0
  git rev-parse --abbrev-ref HEAD 2>/dev/null
}

prompt_git_marker() {
  [ -n "$(git status --porcelain 2>/dev/null)" ] && printf '*'
}

prompt_segment_git() {
  local branch marker
  branch=$(prompt_git_branch)
  [ -n "$branch" ] || return 0
  marker=$(prompt_git_marker)
  if [ "$PROMPT_COLOR" = "1" ]; then
    printf '%s%s%s%s' "$(prompt_color 35)" "$branch" "$marker" "$(prompt_color_reset)"
  else
    printf '%s%s' "$branch" "$marker"
  fi
}
