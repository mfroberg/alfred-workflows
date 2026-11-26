#!/usr/bin/env zsh

export WEZTERM_UNIX_SOCKET=$HOME/.local/share/wezterm/sock
# Bundled in the workflow and sourced by its scripts. Provides wezterm-create-workspace and wezterm-list-workspaces.
# Example: source /path/to/wezterm_setup.sh

# Create a WezTerm workspace by name, only if it does not exist.
# Usage: wezterm-create-workspace <workspace_name> <folder_name> [-- <command> [args...]]
# Example: wezterm-create-workspace my-ws ~/project
# Example: wezterm-create-workspace my-ws ~/project -- nvim
wezterm-create-workspace() {
  if [ $# -lt 2 ]; then
    echo "Usage: wezterm-create-workspace <workspace_name> <folder_name> [-- <command> [args...]]" >&2
    return 1
  fi

  local WORKSPACE_NAME="$1"
  local FOLDER="$2"
  shift 2

  if [ ! -d "$FOLDER" ]; then
    echo "Error: Folder '$FOLDER' does not exist" >&2
    return 1
  fi

  FOLDER=$(cd "$FOLDER" && pwd)

  local PROG=()
  if [ $# -gt 0 ]; then
    if [ "$1" = "--" ]; then
      shift
      PROG=("$@")
    else
      PROG=("$@")
    fi
  fi

  # When running a command, wrap it in a login shell so it gets your profile (PATH, etc.),
  # then when the command exits we stay in a zsh shell instead of closing the pane.
  # (WezTerm spawns inherit its GUI app environment, so without -l the first run has minimal PATH.)
  if [ ${#PROG[@]} -gt 0 ]; then
    PROG=(zsh -l -c '"$@" ; exec zsh -l' _ "${PROG[@]}")
  fi

  # If WezTerm is not running, start it with the workspace (creates the workspace)
  if ! wezterm cli list 2>/dev/null >/dev/null; then
    if [ ${#PROG[@]} -gt 0 ]; then
      wezterm start --workspace "$WORKSPACE_NAME" --cwd "$FOLDER" -- "${PROG[@]}"
    else
      wezterm start --workspace "$WORKSPACE_NAME" --cwd "$FOLDER"
    fi
    return 0
  fi

  # Check if workspace already exists
  if command -v jq >/dev/null 2>&1; then
    local EXISTING_WORKSPACES
    EXISTING_WORKSPACES=$(wezterm cli list --format json 2>/dev/null | jq -r '.[].workspace' | sort -u)
    if echo "$EXISTING_WORKSPACES" | grep -q "^${WORKSPACE_NAME}$"; then
      # Workspace exists, do nothing
      return 0
    fi
  fi

  # Workspace does not exist, create it by spawning a new window
  if [ ${#PROG[@]} -gt 0 ]; then
    wezterm cli spawn --new-window --workspace "$WORKSPACE_NAME" --cwd "$FOLDER" -- "${PROG[@]}"
  else
    wezterm cli spawn --new-window --workspace "$WORKSPACE_NAME" --cwd "$FOLDER"
  fi
}

# List all active WezTerm workspaces (one per line). Requires wezterm and jq.
wezterm-list-workspaces() {
  if ! command -v wezterm >/dev/null 2>&1; then
    echo "wezterm: command not found" >&2
    return 1
  fi
  if ! wezterm cli list 2>/dev/null >/dev/null; then
    echo "No WezTerm instances running"
    return 0
  fi
  if ! command -v jq >/dev/null 2>&1; then
    echo "jq: command not found (install with: brew install jq)" >&2
    return 1
  fi
  wezterm cli list --format json 2>/dev/null | jq -r '.[].workspace' | sort -u
}

# Delete a WezTerm workspace by closing all its panes.
# Usage: wezterm-delete-workspace <workspace_name>
wezterm-delete-workspace() {
  if [ $# -lt 1 ] || [ -z "$1" ]; then
    echo "Usage: wezterm-delete-workspace <workspace_name>" >&2
    return 1
  fi

  local WORKSPACE="$1"

  if ! command -v wezterm >/dev/null 2>&1; then
    echo "wezterm: command not found" >&2
    return 1
  fi
  if ! wezterm cli list 2>/dev/null >/dev/null; then
    echo "Error: WezTerm is not running" >&2
    return 1
  fi
  if ! command -v jq >/dev/null 2>&1; then
    echo "jq: command not found (install with: brew install jq)" >&2
    return 1
  fi

  local JSON_DATA PANE_IDS
  JSON_DATA=$(wezterm cli list --format json 2>/dev/null)
  PANE_IDS=$(echo "$JSON_DATA" | jq -r ".[] | select(.workspace == \"$WORKSPACE\") | .pane_id")

  if [ -z "$PANE_IDS" ]; then
    echo "Error: No panes found in workspace '$WORKSPACE'" >&2
    return 1
  fi

  echo "$PANE_IDS" | while read -r pane_id; do
    if [ -n "$pane_id" ]; then
      wezterm cli kill-pane --pane-id "$pane_id" 2>/dev/null
    fi
  done

  echo "Workspace '$WORKSPACE' deleted (all panes closed)"
}
