# ws-layout: open (or gather) the windows for workspaces 1, 2 and 4 and put
# them where they belong. Run it with alt-shift-; then l, or `ws-layout`.
#
#   1:  Ladybird | kitty
#   2:  kitty    | Claude
#   4:  Signal   |
#       -------- | Spotify
#       Slack    |
#
# Safe to run again: windows already in place are reused, missing apps are
# opened. Single-window apps (Ladybird, Claude, Signal, Slack, Spotify) are
# pulled from wherever they are; kitty gets a new window unless one is
# already on the target workspace, so your other terminals stay put.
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

# wait_for_new <app name> <ids that existed before>...: print the new window's id
wait_for_new() {
  local app=$1 id i
  shift
  local before=" $* "
  local -a now
  for ((i = 0; i < 100; i++)); do # up to ~20 s; Slack is slow to start
    mapfile -t now < <(ids_of "$app")
    for id in "${now[@]}"; do
      if [[ $before != *" $id "* && $claimed != *" $id "* ]]; then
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
  local -a ids
  slot_id=""

  mapfile -t ids < <(ids_of "$app" "$ws")
  slot_id=$(first_unclaimed "${ids[@]}") || slot_id=""

  if [[ -z $slot_id && $kind == reuse ]]; then
    mapfile -t ids < <(ids_of "$app")
    slot_id=$(first_unclaimed "${ids[@]}") || slot_id=""
  fi

  if [[ -z $slot_id ]]; then
    mapfile -t ids < <(ids_of "$app")
    if "$@" >/dev/null 2>&1; then
      slot_id=$(wait_for_new "$app" "${ids[@]}") || slot_id=""
    fi
  fi

  if [[ -z $slot_id ]]; then
    echo "ws-layout: no $app window, skipping it" >&2
    return 0
  fi
  claimed+="$slot_id "
  aerospace move-node-to-workspace --window-id "$slot_id" "$ws"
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

  aerospace flatten-workspace-tree --workspace "$ws"
  aerospace layout --window-id "${ids[0]}" h_tiles || true
  total=$(aerospace list-windows --workspace "$ws" --count)
  # Push each window to the far left, last one first
  for ((i = ${#ids[@]} - 1; i >= 0; i--)); do
    for ((n = 1; n < total; n++)); do
      aerospace move --window-id "${ids[i]}" --boundaries-action stop left || true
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
slot 4 reuse Signal /usr/bin/open -a Signal
signal=$slot_id
slot 4 reuse Slack /usr/bin/open -a Slack
slack=$slot_id
slot 4 reuse Spotify /usr/bin/open -a Spotify
spotify=$slot_id

row 1 "$ladybird" "$term1"
row 2 "$term2" "$claude"
row 4 "$signal" "$slack" "$spotify"

# Workspace 4: Signal and Slack share the left column, Signal on top
if [[ -n $signal && -n $slack ]]; then
  aerospace join-with --window-id "$slack" left
  aerospace move --window-id "$signal" --boundaries-action stop up || true
fi

aerospace workspace "$start_ws"
