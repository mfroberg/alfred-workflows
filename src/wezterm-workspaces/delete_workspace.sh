#!/usr/bin/env zsh
# Delete the selected WezTerm workspace. Argument: workspace name (from Alfred {query}).

set -e
WEZTERM_SCRIPT="$HOME/.zsh_sources/wezterm.sh"

if [[ ! -f "$WEZTERM_SCRIPT" ]]; then
  echo "Error: wezterm.sh not found at ~/.zsh_sources/wezterm.sh" >&2
  exit 1
fi

source "$WEZTERM_SCRIPT"

workspace="$1"
if [[ -z "$workspace" ]]; then
  echo "Error: no workspace name passed" >&2
  exit 1
fi

wezterm-delete-workspace "$workspace"
