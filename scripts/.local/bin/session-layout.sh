#!/bin/bash
# Arrange windows at startup:
# - WS1 (DP-6, left):           Chrome work profile (all session-restored
#                               work windows go here)
# - WS2 (DP-4, center):         Alacritty
# - WS3 (DP-5, above center):   Gmail(top)+Calendar(bottom) | Slack
# The personal Chrome profile (incl. TOKIMEKI / X) is not used here: it lives
# in the hidenba-home session (Ctrl+Alt+F2).

# Seconds to wait after the first work Chrome window appears before
# snapshotting — session restore can spawn additional work windows in this
# window of time and they must all be classified as "work".
WORK_CHROME_SETTLE_SECONDS=4

list_chrome_ids() {
    niri msg -j windows | python3 -c "
import json, sys
print(' '.join(str(w['id']) for w in sorted(
    (w for w in json.load(sys.stdin) if w['app_id']=='google-chrome'),
    key=lambda w: w['id']
)))
"
}

wait_for_app() {
    local app_id="$1"
    local index="${2:-0}"
    # Sort by window id ascending so the index reflects creation order — niri's
    # default window list order is not stable, which would otherwise let later-
    # focused windows reorder the matches.
    for i in $(seq 1 60); do
        local wid
        wid=$(niri msg -j windows | python3 -c "
import json,sys
ws=sorted([w for w in json.load(sys.stdin) if w['app_id']=='$app_id'], key=lambda w: w['id'])
if len(ws) > $index: print(ws[$index]['id'])
" 2>/dev/null)
        if [ -n "$wid" ]; then
            echo "$wid"
            return 0
        fi
        sleep 0.5
    done
    return 1
}

move_to_workspace() {
    local wid="$1"
    local ws="$2"
    [ -n "$wid" ] || return
    niri msg action move-window-to-workspace --window-id "$wid" --focus false "$ws"
    sleep 0.2
}

focus() {
    local wid="$1"
    [ -n "$wid" ] || return
    niri msg action focus-window --id "$wid"
    sleep 0.2
}

# === Collect work Chrome windows ===
# Wait for the first work window to appear, let session restore settle, then
# snapshot every "google-chrome" window id (= work windows, sent to WS1).
for i in $(seq 1 60); do
    if [ -n "$(list_chrome_ids)" ]; then
        break
    fi
    sleep 0.5
done
sleep "$WORK_CHROME_SETTLE_SECONDS"
work_chrome_ids="$(list_chrome_ids)"

# Wait for the remaining apps.
alacritty_id=$(wait_for_app "Alacritty")
gmail_id=$(wait_for_app "chrome-fmgjjmmmlfnkbppncabfkddbjimcfncm-Profile_1")
calendar_id=$(wait_for_app "chrome-kjbdgfilnfhdoflbpgamdcdgpehopbep-Profile_1")
slack_id=$(wait_for_app "slack")

sleep 0.5

# Move all work Chrome windows to WS1 (top of DP-6).
for wid in $work_chrome_ids; do
    move_to_workspace "$wid" "WS1"
done
move_to_workspace "$alacritty_id" "WS2"
move_to_workspace "$gmail_id" "WS3"
move_to_workspace "$calendar_id" "WS3"
move_to_workspace "$slack_id" "WS3"

sleep 0.5

# === WS3: build column order explicitly ===
# Target: [gmail+calendar] | slack
# After all moves to WS3, columns are in unknown order.

niri msg action focus-workspace "WS3"
sleep 0.3

# Step 1: slack → last
focus "$slack_id"
niri msg action move-column-to-last
sleep 0.2

# Step 2: calendar → first, then gmail → first (order: gmail | calendar | slack)
focus "$calendar_id"
niri msg action move-column-to-first
sleep 0.2
focus "$gmail_id"
niri msg action move-column-to-first
sleep 0.2

# Step 3: merge — gmail consumes calendar from the right (calendar below gmail)
focus "$gmail_id"
niri msg action consume-or-expel-window-right
sleep 0.3

# Final order: [gmail(top)+calendar(bottom)] | [slack]

# === Set column widths ===
[ -n "$gmail_id" ] && { focus "$gmail_id"; niri msg action set-column-width "50%"; sleep 0.1; }
[ -n "$slack_id" ] && { focus "$slack_id"; niri msg action set-column-width "50%"; sleep 0.1; }

# Return focus to WS2 (Alacritty)
niri msg action focus-workspace "WS2"
