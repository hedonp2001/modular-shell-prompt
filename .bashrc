# shellcheck shell=bash
# Entry point: wires the modular prompt into PROMPT_COMMAND.

PROMPT_ROOT="${PROMPT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/prompt}"

# shellcheck source=prompt/core.sh
. "$PROMPT_ROOT/core.sh"

for segment in git exit_code; do
  # shellcheck source=/dev/null
  . "$PROMPT_ROOT/segments/${segment}.sh"
done

prompt_load_config
prompt_register_segment git
prompt_register_segment exit_code

prompt_hook() {
  local status=$?
  prompt_build_ps1 "$status"
}

PROMPT_COMMAND="prompt_hook${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
