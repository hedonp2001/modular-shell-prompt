# modular-shell-prompt

A modular bash prompt assembled from independent segments. Each segment is a
function that prints a string; the core renderer joins the non-empty results
and installs the result as PS1 from a PROMPT_COMMAND hook.

Segments shipped: `git` (branch plus a dirty marker) and `exit_code` (shown
only when the previous command failed).

## Configuration

`prompt/config.json` holds the separator, the colour toggle, and a
comma-separated `disabled` list. Setting `PROMPT_DISABLED=git` in the
environment overrides the file value.

## Usage

Clone and source the entry point from your shell rc file:

    git clone https://github.com/hedonp2001/modular-shell-prompt
    echo '. ~/modular-shell-prompt/.bashrc' >> ~/.bashrc

Run the checks with `bash tests/run.sh`.
