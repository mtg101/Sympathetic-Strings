#!/usr/bin/env bash
# Takes a picture of each screen on a virtual screen: Linux, Xvfb and software OpenGL (Mesa), so no
# window opens anywhere. Run by GitHub on every push (.github/workflows/tests.yml, "screenshots");
# python tools/shots.py fetches the latest run's pictures. Godot's Compatibility renderer, not the
# game's Forward+ (no graphics card here): layout, the sky and the shapes show; glow and light are plainer.
#
#   GODOT=./godot tools/take_shots.sh [folder]
set -u
GODOT=${GODOT:-./godot}
OUT=${1:-shots}
mkdir -p "$OUT"
failed=0

shoot() {
    local name=$1 scene=$2
    shift 2
    timeout 120 xvfb-run -a -s "-screen 0 1600x900x24" "$GODOT" --path . \
        --rendering-method gl_compatibility --rendering-driver opengl3 --audio-driver Dummy \
        --resolution 1600x900 "$scene" -- --shot="$PWD/$OUT/$name.png" --quiet "$@" > "$OUT/$name.log" 2>&1
    if [ -f "$OUT/$name.png" ]; then
        echo "$name: taken"
    else
        echo "$name: NOT taken (its log: $OUT/$name.log)"
        tail -20 "$OUT/$name.log"
        failed=1
    fi
}

shoot title res://scenes/title.tscn
shoot yard res://scenes/yard.tscn
shoot system res://scenes/system.tscn
shoot system-map res://scenes/system.tscn --open=system_map
shoot galaxy-map res://scenes/system.tscn --open=galaxy_map
exit $failed
