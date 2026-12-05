#!/bin/bash
# Auto-disable laptop display when external monitor is connected
# Re-enable when external monitor is disconnected (regardless of lid state)

set -e

SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
LOCK="${XDG_RUNTIME_DIR:-/tmp}/omarchy-auto-disable-internal.lock"

INTERNAL=$(omarchy-hyprland-monitor-laptop)
TOGGLES_DIR="$HOME/.local/state/omarchy/toggles/hypr"
DISABLE_FLAG="$TOGGLES_DIR/internal-monitor-external-active-disable.lua"

[[ -n $INTERNAL ]] || exit 0

disable_internal() {
  mkdir -p "$TOGGLES_DIR"
  local config
  config=$(printf 'hl.monitor({ output = "%s", disabled = true })' "$INTERNAL")

  if [[ ! -f $DISABLE_FLAG ]] || [[ $(< "$DISABLE_FLAG") != $config ]]; then
    printf '%s\n' "$config" >"$DISABLE_FLAG"
    omarchy-restart-hyprctl
  fi
}

enable_internal() {
  if [[ -f $DISABLE_FLAG ]]; then
    rm -f "$DISABLE_FLAG"
    omarchy-restart-hyprctl
  fi
}

sync_external_monitor_state() {
  (
    flock -n 9 || exit 0

    if omarchy-hyprland-monitor-external-active; then
      disable_internal
    else
      enable_internal
    fi
  ) 9>"$LOCK"
}

# Initial sync
sync_external_monitor_state

# Watch for monitor changes
while read -r event; do
  case "$event" in
    monitoradded\>\>*|monitoraddedv2\>\>*|monitorremoved\>\>*|monitorremovedv2\>\>*)
      sync_external_monitor_state
      ;;
  esac
done < <(socat -U - "UNIX-CONNECT:$SOCKET")
