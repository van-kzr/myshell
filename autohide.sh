
#!/bin/bash

# ==========================================
# QUICKSHELL AUTO HIDE - NIRI MONITOR
# ==========================================

set -u

LAST_STATE=""

get_state() {
    local workspace_id
    local window_count

    workspace_id=$(
        niri msg --json workspaces 2>/dev/null |
        jq -r '.[] | select(.is_focused) | .id' |
        head -n 1
    )

    # Tidak ada workspace aktif
    if [[ -z "$workspace_id" ]]; then
        echo "state1"
        return
    fi

    window_count=$(
        niri msg --json windows 2>/dev/null |
        jq --argjson ws "$workspace_id" \
        '[.[] | select(.workspace_id == $ws)] | length'
    )

    # Minimal satu window pada workspace aktif
    if [[ "$window_count" =~ ^[0-9]+$ ]] &&
       (( window_count > 0 )); then
        echo "state2"
    else
        echo "state1"
    fi
}

update_state() {
    local current_state

    current_state=$(get_state)

    if [[ "$current_state" != "$LAST_STATE" ]]; then
        printf '%s\n' "$current_state"
        LAST_STATE="$current_state"
    fi
}

# Initial state
update_state

# Monitor Niri events
niri msg --json event-stream 2>/dev/null |
while IFS= read -r event; do
    update_state
done
