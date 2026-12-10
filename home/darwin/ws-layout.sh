# ws-layout: open (or gather) the windows for workspaces 1, 2 and 4 and put
# them where they belong. Run it with alt-shift-ø then l (the key right of L,
# `;` on a US layout), or `ws-layout` in a terminal.
#
#   1:  Ladybird | kitty
#   2:  kitty    | Claude
#   4:  Signal   |
#       -------- | Spotify
#       Slack    |
#
# Safe to run again. Single-window apps (Ladybird, Claude, Signal, Slack,
# Spotify) are always opened with `open`, which launches them, unhides them
# or brings back a closed window, and their window is pulled from wherever
# it is. kitty gets a new window unless one is already on the target
# workspace, so your other terminals stay put.
#
# App names are what `aerospace list-windows --all` prints in its second
# column. kitty_app is defined by aerospace.nix, which prepends it here.

claimed=" " # window ids already given a slot, space separated
slot_id=""  # result of the last `slot` call

# ids_of <app name> [workspace]: window ids, one per line
ids_of() {
  local scope=(--all)
  if (($# > 1)); then scope=(--workspace "$2"); fi
  aerospace list-windows "${scope[@]}" --format '%{window-id}|%{app-name}' |
    awk -F'|' -v app="$1" '$2 == app { print $1 }'
}

# first_unclaimed <id>...: print the first id that no slot has taken yet
first_unclaimed() {
  local id
  for id in "$@"; do
    if [[ $claimed != *" $id "* ]]; then
      echo "$id"
      return 0
    fi
  done
  return 1
}

# find_window <app name> <workspace> <ids to ignore>...: poll for an unclaimed
# window of the app (one already on the workspace first), up to ~20 s
find_window() {
  local app=$1 ws=$2 id i
  shift 2
  local ignore=" $* "
  local -a ids
  for ((i = 0; i < 100; i++)); do
    mapfile -t ids < <(ids_of "$app" "$ws"; ids_of "$app")
    for id in "${ids[@]}"; do
      if [[ $ignore != *" $id "* && $claimed != *" $id "* ]]; then
        echo "$id"
        return 0
      fi
    done
    sleep 0.2
  done
  return 1
}

# slot <workspace> <reuse|new> <app name> <command that opens it>...
# Finds or opens a window of the app and moves it to the workspace.
# Leaves its id in $slot_id (empty if no window turned up).
slot() {
  local ws=$1 kind=$2 app=$3
  shift 3
  local -a ids=()
  slot_id=""

  if [[ $kind == new ]]; then
    mapfile -t ids < <(ids_of "$app" "$ws")
    slot_id=$(first_unclaimed "${ids[@]}") || slot_id=""
    if [[ -n $slot_id ]]; then
      claimed+="$slot_id "
      return 0
    fi
    mapfile -t ids < <(ids_of "$app") # a new window must not be one of these
  fi

  if ! "$@" >/dev/null 2>&1; then
    echo "ws-layout: could not open $app" >&2
    return 0
  fi
  if ! slot_id=$(find_window "$app" "$ws" "${ids[@]}"); then
    slot_id=""
    echo "ws-layout: no $app window showed up, skipping it" >&2
    return 0
  fi
  claimed+="$slot_id "
  aerospace move-node-to-workspace --window-id "$slot_id" "$ws" 2>/dev/null || true
}

# row <workspace> <window id>...: make the workspace one flat row with these
# windows first, left to right (any other windows end up to their right).
row() {
  local ws=$1 id i n total
  shift
  local -a ids=()
  for id in "$@"; do
    if [[ -n $id ]]; then ids+=("$id"); fi
  done
  if ((${#ids[@]} == 0)); then return 0; fi

  # Floating windows can't be moved, so make sure ours are tiles
  for id in "${ids[@]}"; do
    aerospace layout --window-id "$id" tiling >/dev/null 2>&1 || true
  done
  aerospace flatten-workspace-tree --workspace "$ws"
  aerospace layout --window-id "${ids[0]}" h_tiles >/dev/null 2>&1 || true
  total=$(aerospace list-windows --workspace "$ws" --count)
  # Push each window to the far left, last one first
  for ((i = ${#ids[@]} - 1; i >= 0; i--)); do
    for ((n = 1; n < total; n++)); do
      aerospace move --window-id "${ids[i]}" --boundaries-action stop left 2>/dev/null || true
    done
  done
}

start_ws=$(aerospace list-workspaces --focused)
open_kitty=(/usr/bin/open -na "$kitty_app" --args --directory "$HOME")

slot 1 reuse Ladybird /usr/bin/open -a Ladybird
ladybird=$slot_id
slot 1 new kitty "${open_kitty[@]}"
term1=$slot_id
slot 2 new kitty "${open_kitty[@]}"
term2=$slot_id
slot 2 reuse Claude /usr/bin/open -a Claude
claude=$slot_id
# Name the app bundles so the right copy opens. Signal is the self-updating
# download in /Applications (it upgrades its database past what nixpkgs ships)
slot 4 reuse Signal /usr/bin/open /Applications/Signal.app
signal=$slot_id
slot 4 reuse Slack /usr/bin/open -a Slack
slack=$slot_id
slot 4 reuse Spotify /usr/bin/open "/Applications/Nix Apps/Spotify.app"
spotify=$slot_id

row 1 "$ladybird" "$term1"
row 2 "$term2" "$claude"
row 4 "$signal" "$slack" "$spotify"

# Workspace 4: Signal and Slack share the left column, Signal on top
if [[ -n $signal && -n $slack ]]; then
  aerospace join-with --window-id "$slack" left || true
  aerospace move --window-id "$signal" --boundaries-action stop up 2>/dev/null || true
fi

aerospace workspace "$start_ws"
