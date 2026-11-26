#!/usr/bin/env zsh
# Delete the selected WezTerm workspace. Argument: workspace name (from Alfred {query}).

set -e
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
WEZTERM_SCRIPT="${0:A:h}/wezterm.sh"

if [[ ! -f "$WEZTERM_SCRIPT" ]]; then
  echo "Error: wezterm.sh not found next to this script" >&2
  exit 1
fi

source "$WEZTERM_SCRIPT"

workspace="$1"
if [[ -z "$workspace" ]]; then
  echo "Error: no workspace name passed" >&2
  exit 1
fi

wezterm-delete-workspace "$workspace"
