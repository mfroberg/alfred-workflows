#!/usr/bin/env zsh
# List WezTerm workspaces and output Alfred Script Filter JSON.
# Sources wezterm.sh from ~/.zsh_sources/

set -e
WEZTERM_SCRIPT="$HOME/.zsh_sources/wezterm.sh"

if [[ ! -f "$WEZTERM_SCRIPT" ]]; then
  echo '{"items":[{"title":"Error","subtitle":"wezterm.sh not found at ~/.zsh_sources/wezterm.sh","valid":false}]}'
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
