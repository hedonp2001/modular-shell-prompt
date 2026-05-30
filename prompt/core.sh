# shellcheck shell=bash
# Core renderer for the modular prompt: registry, colour handling, config.

PROMPT_ROOT=${PROMPT_ROOT:-"$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"}
PROMPT_SEGMENTS=()
PROMPT_SEPARATOR=${PROMPT_SEPARATOR:-" "}
PROMPT_COLOR=${PROMPT_COLOR:-1}
PROMPT_LAST_STATUS=0

prompt_register_segment() {
  local name="$1" existing
  for existing in "${PROMPT_SEGMENTS[@]}"; do
    [ "$existing" = "$name" ] && return 0
  done
  PROMPT_SEGMENTS+=("$name")
}

prompt_segment_enabled() {
  local name="$1"
  case ",${PROMPT_DISABLED:-}," in
    *",${name},"*) return 1 ;;
  esac
  return 0
}

prompt_color() {
  [ "$PROMPT_COLOR" = "1" ] || return 0
  printf '\001\033[%sm\002' "$1"
}

prompt_color_reset() {
  [ "$PROMPT_COLOR" = "1" ] || return 0
  printf '\001\033[0m\002'
}

prompt_config_value() {
  local key="$1" file="${PROMPT_ROOT}/config.json"
  [ -f "$file" ] || return 0
  sed -n "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\"\{0,1\}\([^\",]*\)\"\{0,1\}.*/\1/p" \
    "$file" | head -n 1
}

prompt_load_config() {
  local value
  value=$(prompt_config_value separator)
  [ -n "$value" ] && PROMPT_SEPARATOR="$value"
  value=$(prompt_config_value disabled)
  [ -n "$value" ] && PROMPT_DISABLED="$value"
  value=$(prompt_config_value color)
  [ -n "$value" ] && PROMPT_COLOR="$value"
}

prompt_render_segment() {
  local name="$1" fn="prompt_segment_${1}" output
  declare -F "$fn" >/dev/null 2>&1 || return 0
  output=$("$fn")
  [ -n "$output" ] || return 0
  printf '%s' "$output"
}

prompt_render() {
  local status="$1" name piece result=""
  PROMPT_LAST_STATUS="$status"
  for name in "${PROMPT_SEGMENTS[@]}"; do
    prompt_segment_enabled "$name" || continue
    piece=$(prompt_render_segment "$name")
    [ -n "$piece" ] || continue
    if [ -n "$result" ]; then
      result="${result}${PROMPT_SEPARATOR}${piece}"
    else
      result="$piece"
    fi
  done
  printf '%s' "$result"
}

prompt_build_ps1() {
  local body
  body=$(prompt_render "$1")
  PS1="${body} "
}
