#!/usr/bin/env zsh
# List WezTerm workspaces and output Alfred Script Filter JSON.
# Sources the wezterm.sh bundled next to this script.

set -e
WEZTERM_SCRIPT="${0:A:h}/wezterm.sh"

if [[ ! -f "$WEZTERM_SCRIPT" ]]; then
  echo '{"items":[{"title":"Error","subtitle":"wezterm.sh not found next to this script","valid":false}]}'
  exit 0
fi

source "$WEZTERM_SCRIPT"

items='{"items":['
first=1
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  # Treat "No WezTerm instances running" as empty result
  if [[ "$line" == "No WezTerm instances running" ]]; then
    continue
  fi
  # Escape for JSON: backslash and double-quote
  safe=$(echo -n "$line" | sed 's/\\/\\\\/g; s/"/\\"/g')
  if [[ $first -eq 1 ]]; then
    first=0
  else
    items+=','
  fi
  items+="{\"title\":\"$safe\",\"subtitle\":\"Press Enter to delete this workspace\",\"arg\":\"$safe\"}"
done < <(wezterm-list-workspaces 2>/dev/null || true)

# If no workspaces, show a message
if [[ $first -eq 1 ]]; then
  items+='{"title":"No workspaces","subtitle":"No WezTerm instances running or no workspaces","valid":false}'
fi
items+=']}'
echo "$items"
