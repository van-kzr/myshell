#!/bin/bash

STATE_FILE="$HOME/.cache/quickshell_bar_state"

mkdir -p "$(dirname "$STATE_FILE")"

# Default saat login: auto-hide
echo "state1" > "$STATE_FILE"

echo "📡 Memantau Niri untuk auto-hide Quickshell..."
echo "Tekan Ctrl+C untuk berhenti."
echo

prev_state=""

niri msg --json event-stream 2>/dev/null |
while read -r event; do

    ws=$(
        niri msg --json workspaces 2>/dev/null |
        jq -r '.[] | select(.is_focused) | .id'
    )

    [ -z "$ws" ] && continue

    count=$(
        niri msg --json windows 2>/dev/null |
        jq "[.[] | select(.workspace_id == $ws)] | length"
    )

    overview_open=$(
        niri msg --json overview-state 2>/dev/null |
        jq -r '.is_open'
    )

    state="${ws}:${count}:${overview_open}"

    if [ "$state" != "$prev_state" ]; then

        if [ "$overview_open" = "false" ] &&
           [ "$count" -gt 0 ]; then

            echo "state2" > "$STATE_FILE"

            echo "📶 Bar selalu tampil"

        else

            echo "state1" > "$STATE_FILE"

            echo "🕶️ Bar auto-hide"

        fi

        prev_state="$state"
    fi
done