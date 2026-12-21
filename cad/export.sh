#!/bin/bash
# Export all printable parts to ./stl and validate them with admesh.
cd "$(dirname "$0")"
OPENSCAD=${OPENSCAD:-openscad-nightly}   # override, e.g. OPENSCAD=openscad ./export.sh
exp() { "$OPENSCAD" --backend=manifold "${@:3}" -D "part=\"$1\"" -o stl/$2.stl magic_dvd_stand.scad 2>&1 | grep -iE "error|warning" | grep -v EGL; }
mkdir -p stl
exp base  base_pi4 -D pi_model=4
exp base  base_pi5 -D pi_model=5
exp top   top_stand
exp tray  pn532_tray
exp pin   tray_pin_x2
exp oled_bracket oled_bracket
exp grommet hdmi_grommet_TPU
exp foot  foot_TPU_x4
exp fit_test fit_test_oled_esp32
for f in stl/*.stl; do
  a=$(admesh "$f" 2>&1)
  printf "%-28s %s | %s | parts=%s | bad-edges=%s\n" "$(basename $f)" \
    "$(echo "$a" | awk '/Size/{x=$NF} /Min X/{} END{}' )" \
    "$(echo "$a" | grep -E '^Volume' | awk '{print "vol="$3}')" \
    "$(echo "$a" | grep 'Number of parts' | awk '{print $5}')" \
    "$(echo "$a" | grep 'Facets with 1 disconnected' | awk '{print $NF}')"
  python3 stlinfo.py "$f" | sed 's/^/      /'
done
