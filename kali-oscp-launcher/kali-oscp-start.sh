#!/usr/bin/env bash
# Kali OSCP workspace launcher
# Opens one tmux session with three tabs (tmux "windows"):
#   1. root   -> runs system updates, then drops into a root shell
#   2. tools  -> 3 panes: Wireshark on the VPN, Burp Suite, Downloads folder
#   3. shell  -> a free shell for everything else
# Optional: a 4th tab that starts OpenVPN from your .ovpn file.
# Run it from a terminal:  ./kali-oscp-start.sh
# Test without side effects:  DRY_RUN=1 ./kali-oscp-start.sh

set -u

# ---------- Settings: edit these ----------
VPN_IFACE="tun0"                  # interface name of your OSCP VPN
OVPN_FILE=""                      # e.g. "$HOME/Downloads/universal.ovpn". Blank = skip VPN tab
DOWNLOADS_DIR="$HOME/Downloads"   # folder for the Downloads pane
SESSION="oscp"                    # tmux session name
DRY_RUN="${DRY_RUN:-0}"           # 1 = print echo lines instead of running tools
# ------------------------------------------

if ! command -v tmux >/dev/null 2>&1; then
  echo "tmux is not installed. Run: sudo apt install -y tmux"
  exit 1
fi

# Re-attach if the session already exists. This avoids duplicate windows.
if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "Session '$SESSION' already running. Re-attaching."
  if [ -n "${TMUX:-}" ]; then tmux switch-client -t "$SESSION"; else tmux attach -t "$SESSION"; fi
  exit 0
fi

# Build the commands each pane will run.
if [ "$(id -u)" -eq 0 ]; then
  ROOT_CMD='apt update && apt full-upgrade -y; echo "[done] Updates finished. This is your root shell."'
else
  ROOT_CMD='sudo apt update && sudo apt full-upgrade -y; sudo -i'
fi
WIRESHARK_CMD="until ip link show $VPN_IFACE >/dev/null 2>&1; do echo 'Waiting for $VPN_IFACE (start your VPN)...'; sleep 3; done; wireshark -i $VPN_IFACE -k"
BURP_CMD="burpsuite"
DOWNLOADS_CMD="cd \"$DOWNLOADS_DIR\" && ls -lah"
VPN_CMD="sudo openvpn --config \"$OVPN_FILE\""

if [ "$DRY_RUN" = "1" ]; then
  ROOT_CMD="echo DRY RUN: would run updates"
  WIRESHARK_CMD="echo DRY RUN: would run wireshark on $VPN_IFACE"
  BURP_CMD="echo DRY RUN: would run burpsuite"
  VPN_CMD="echo DRY RUN: would run openvpn with $OVPN_FILE"
fi

# Tab 1: root and updates
tmux new-session -d -s "$SESSION" -n root -x 220 -y 55
tmux send-keys -t "$SESSION:root" "$ROOT_CMD" C-m

# Tab 2: three panes side by side
tmux new-window -t "$SESSION" -n tools
tmux split-window -h -t "$SESSION:tools"
tmux split-window -h -t "$SESSION:tools"
tmux select-layout -t "$SESSION:tools" even-horizontal
tmux select-pane -t "$SESSION:tools.0" -T "Wireshark ($VPN_IFACE)"
tmux select-pane -t "$SESSION:tools.1" -T "Burp Suite"
tmux select-pane -t "$SESSION:tools.2" -T "Downloads"
tmux send-keys -t "$SESSION:tools.0" "$WIRESHARK_CMD" C-m
tmux send-keys -t "$SESSION:tools.1" "$BURP_CMD" C-m
tmux send-keys -t "$SESSION:tools.2" "$DOWNLOADS_CMD" C-m

# Tab 3: free shell
tmux new-window -t "$SESSION" -n shell

# Optional tab 4: VPN
if [ -n "$OVPN_FILE" ]; then
  tmux new-window -t "$SESSION" -n vpn
  tmux send-keys -t "$SESSION:vpn" "$VPN_CMD" C-m
fi

# Quality of life: mouse clicks switch panes and tabs, pane titles show on top.
tmux set-option -t "$SESSION" mouse on
tmux set-option -t "$SESSION" pane-border-status top
tmux set-option -t "$SESSION" pane-border-format " #{pane_title} "

# Start on the tools tab, then attach.
tmux select-window -t "$SESSION:tools"
if [ -n "${TMUX:-}" ]; then tmux switch-client -t "$SESSION"; else tmux attach -t "$SESSION"; fi
