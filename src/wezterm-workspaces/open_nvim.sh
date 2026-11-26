#!/usr/bin/env zsh
# Open nvim in a WezTerm workspace for the selected path.
# A folder opens itself; a file (.sln, .slnx, .wtr, ...) opens its parent folder.
# Argument: selected path (from Alfred {query}).
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
source "${0:A:h}/wezterm.sh"

query="$1"
[[ -n "$query" ]] || { echo "Error: no path passed" >&2; exit 1; }

if [[ -d "$query" ]]; then
  dir="$query"
else
  dir="${query%/*}"
fi
session_name=$(basename "$query" | sed 's/\.[^.]*$//' | tr -d '.')

wezterm-create-workspace "$session_name" "$dir" nvim
