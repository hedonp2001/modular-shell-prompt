# shellcheck shell=bash
# Exit code segment: silent on success, bracketed status on failure.

prompt_segment_exit_code() {
  local status="${1:-$PROMPT_LAST_STATUS}"
  [ "$status" -eq 0 ] && return 0
  if [ "$PROMPT_COLOR" = "1" ]; then
    printf '%s[%s]%s' "$(prompt_color 31)" "$status" "$(prompt_color_reset)"
  else
    printf '[%s]' "$status"
  fi
}
