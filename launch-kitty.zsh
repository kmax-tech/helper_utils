# old command to launch kitty

# open -a "$KITTY_BIN" -n --args --single-instance --instance-group sautomator --directory ~
# open -a "$KITTY_BIN" -n --args -o allow_remote_control=yes --listen-on "$SOCKET" --single-instance --instance-group sautomator --directory ~

# get back to already running kitty instance
#  "/Applications/kitty.app/Contents/MacOS/kitten" @ --to "unix:/tmp/kitty-terminal-main" focus-window

#!/bin/zsh

KITTY_BIN="/Applications/kitty.app/Contents/MacOS/kitty"
KITTEN_BIN="/Applications/kitty.app/Contents/MacOS/kitten"
SOCKET="unix:/tmp/kitty-main"
SOCKET_RAW="/tmp/kitty-main"

start_kitty() {
  echo "Starting new Kitty instance with socket $SOCKET..."
  open -a "$KITTY_BIN" -n --args \
    -o allow_remote_control=yes \
    --listen-on "$SOCKET" \
    --single-instance \
    --instance-group kitty-main \
    --title kitty-main \
    --directory ~
  sleep 1
}

start_kitten() {
  if [[ -S $SOCKET_RAW ]]; then
    "$KITTEN_BIN" @ --to "$SOCKET" launch --type tab &&
    "$KITTEN_BIN" @ --to "$SOCKET" focus-window
    return 0
  else
    return 1
  fi
}

# Try to connect using existing socket
if start_kitten; then
  exit 0
fi

# Start kitty and try again
start_kitty

if start_kitten; then
  exit 0
fi

# Fallback: no socket / remote control failed
echo "Remote Kitty unavailable. Launching fallback instance without remote control..."
open -a "$KITTY_BIN" -n --args \
  --single-instance \
  --instance-group kitty-main \
  --title kitty-main-non-remote \
  --directory ~
exit 1