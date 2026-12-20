# Toggle the kmscon console font between the configured 18px and the 4px
# floor of ./kmscon-zoom-floor.patch. Invoked from tmux (prefix+Z, see
# ./tmux.conf) and runnable by hand as `kmscon-font-toggle`.
#
# Mechanism: inject Ctrl+Minus (zoom out) or Ctrl+Equal (zoom in) through
# ydotool's virtual keyboard. kmscon's input-layer grabs act on them
# before tmux or any pane app sees the keys:
#   grab-zoom-out = CTRL + keysym "minus"   (evdev code 12)
#   grab-zoom-in  = CTRL + keysym "plus" OR "equal" (evdev code 13)
# Grab matching requires exact mods (src/misc/conf.c grab_matches), which
# is why no Shift is sent: Ctrl+Equal already matches the zoom-in grab.
# Keycodes: 29 = KEY_LEFTCTRL, 12 = KEY_MINUS, 13 = KEY_EQUAL.
#
# Whole-VT effect: every pane rescales, and every running kmscon instance
# (tty1, tty2, ...) that has the virtual device open zooms too.
#
# The state file tracks which direction is active. Manual Ctrl+Minus/Plus
# presses can desync it; delete the state file to resync.
export YDOTOOL_SOCKET=/run/ydotool.sock
state="${XDG_RUNTIME_DIR:-/tmp}/kmscon-font-small"
steps=14 # 18px -> 4px at 1px per step (freetype increase_step = 1)

i=0
if [ -f "$state" ]; then
  # currently small -> restore to 18px: Ctrl+Equal
  while [ "$i" -lt "$steps" ]; do
    ydotool key 29:1 13:1 13:0 29:0
    i=$((i + 1))
  done
  rm -f "$state"
else
  # currently 18px -> shrink to 4px: Ctrl+Minus
  while [ "$i" -lt "$steps" ]; do
    ydotool key 29:1 12:1 12:0 29:0
    i=$((i + 1))
  done
  touch "$state"
fi
