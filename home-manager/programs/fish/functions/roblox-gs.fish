# usage: roblox-gs [width] [height] [extra gamescope flags...]
set -l w (test -n "$argv[1]"; and echo $argv[1]; or echo 1280)
set -l h (test -n "$argv[2]"; and echo $argv[2]; or echo 720)
set -l extra $argv[3..]
set -l f $XDG_RUNTIME_DIR/roblox-gs-display
rm -f $f
# gamescope gives Sober a private Xwayland display; record it for roblox-macro.
# Unset WAYLAND_DISPLAY so Sober uses that X display (flatpak fallback-x11).
# --backend sdl: the default wayland backend crashed ~25s into a game on NVIDIA.
gamescope --backend sdl -W $w -H $h $extra -- sh -c 'echo "$DISPLAY" > "$XDG_RUNTIME_DIR/roblox-gs-display"; unset WAYLAND_DISPLAY; exec flatpak run org.vinegarhq.Sober'
rm -f $f
