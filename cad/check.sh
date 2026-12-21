#!/bin/bash
# Collision checks between printed parts and dummy components.
# Zero-volume results are just surfaces touching (boards resting on supports).
cd "$(dirname "$0")"
OPENSCAD=${OPENSCAD:-openscad-nightly}   # override, e.g. OPENSCAD=openscad ./export.sh
mkdir -p .check
for pm in 4 5; do
 for c in base_vs_parts top_vs_parts top_vs_base top_vs_grommet base_vs_grommet parts_vs_parts tray_vs_parts pins_vs_parts tray_hi tray_lo; do
  out=.check/$c.stl; rm -f $out
  msg=$("$OPENSCAD" --backend=manifold -D pi_model=$pm -D "check=\"$c\"" -o $out magic_dvd_stand.scad 2>&1)
  if echo "$msg" | grep -qi "empty"; then echo "pi$pm $c: OK (empty)";
  else echo "pi$pm $c: $(python3 stlinfo.py $out | cut -c1-90)"; fi
 done
done
rm -rf .check
