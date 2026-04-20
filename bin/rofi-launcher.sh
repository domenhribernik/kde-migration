#!/bin/bash

# Check if Rofi is running
if pgrep -x rofi > /dev/null; then
  pkill -x rofi

  # Wait up to 0.5 seconds for Rofi to exit
  for i in {1..5}; do
    if ! pgrep -x rofi > /dev/null; then
      break
    fi
    sleep 0.1
  done

  exit 0
fi

# Launch Rofi
rofi -show drun -normal-window -monitor -1 -no-fixed-num-lines -auto-select &
ROFI_PID=$!

# Wait for the window to appear
sleep 0.25

# Get Rofi window ID
ROFI_WIN_ID=$(xdotool search --sync --onlyvisible --pid $ROFI_PID --name "rofi")

# Hide from taskbar and pager
xprop -id "$ROFI_WIN_ID" -f _NET_WM_STATE 32a -set _NET_WM_STATE \
_NET_WM_STATE_SKIP_TASKBAR,_NET_WM_STATE_SKIP_PAGER,_NET_WM_STATE_ABOVE

# Close Rofi on focus loss
(
  while xdotool getwindowfocus getwindowpid | grep -q "$ROFI_PID"; do
    sleep 0.1
  done
  kill "$ROFI_PID"
) &
