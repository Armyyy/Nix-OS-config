# usage: roblox-macro <interval-seconds> <xdotool args...>
#   roblox-macro 0.5 key e
#   roblox-macro 0.1 click 1
#   roblox-macro 2 keydown w sleep 1 keyup w
if test (count $argv) -lt 2
    echo "usage: roblox-macro <interval> <xdotool args...>" >&2
    return 1
end
set -l f $XDG_RUNTIME_DIR/roblox-gs-display
if not test -s $f
    echo "roblox-gs not running (start it first)" >&2
    return 1
end
set -l d (cat $f)
set -l interval $argv[1]
set -l action $argv[2..]
echo "macro on $d every {$interval}s: xdotool $action  (Ctrl-C to stop)"
while test -s $f
    DISPLAY=$d xdotool $action; or return 1
    sleep $interval
end
