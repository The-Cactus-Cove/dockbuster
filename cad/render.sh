#!/bin/bash
# usage: render.sh name eyex,eyey,eyez,cx,cy,cz [extra openscad args...]
cd "$(dirname "$0")"
OPENSCAD=${OPENSCAD:-openscad-nightly}   # override, e.g. OPENSCAD=openscad ./export.sh
name=$1; cam=$2; shift 2
LIBGL_ALWAYS_SOFTWARE=1 "$OPENSCAD" --backend=manifold --render --colorscheme=Tomorrow \
  --camera=$cam --imgsize=1000,800 "$@" -o renders/$name.png magic_dvd_stand.scad 2>&1 | grep -iE "error|warning:|assert" | grep -v libEGL
echo "done $name"
