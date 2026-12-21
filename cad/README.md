# Dockbuster stand

A 3D-printable stand that holds one standard DVD case, leaning back 15° like a shop display,
with all the Dockbuster electronics hidden inside.

| Assembled | Exploded (case hidden) |
|---|---|
| ![Assembled stand with a DVD case](renders/01_assembled.png) | ![Exploded view](renders/02_exploded.png) |

- **Base:** Raspberry Pi 4 or 5 with a PoE HAT, the ESP32, and the OLED behind a window in the front.
- **Top:** the lid, a cradle for the case, and a hollow backrest with the PN532 reader inside, centered behind the case.

> **Status: not test-printed yet.** The model passes its collision checks against simplified
> models of the electronics, but nobody has printed and assembled it. Read
> [Check these first](#check-these-first) before you spend filament on the big parts.

## Will it fit my parts?

| Part | Designed around |
|---|---|
| DVD case | Standard Amaray case, 135 × 190 × 14 mm. Slim, Blu-ray and multi-disc cases aren't planned for. |
| Raspberry Pi | Pi 4 or Pi 5. The base has up to 30 mm of room above the Pi's board for a HAT. The Pi 4 PoE HAT this was built for measures 16.5 mm. |
| ESP32 | "Type-C D1 Mini" style board, 39 × 31 mm, with headers on the **inner** rows pointing **up** |
| OLED | 0.96" SSD1306 module, up to 28 mm wide and 28 mm high, with a straight header pointing out of the back |
| PN532 | Red "NFC MODULE V3", 42.8 × 40.65 mm, with **right-angle** headers on the side opposite the chips |
| HDMI cable | About 5 mm in diameter |

There's room for Dupont jumper plugs on all three small boards, so you don't have to solder wires directly.
Printer bed: the largest part is 150 × 129 mm and the tallest is 162 mm, so an Ender 3 is big enough.

## Print these

The STLs in [`stl/`](stl/) are already in print orientation. **None of them need supports.**

Print the two test pieces first (see [Fit test](#fit-test)).

| File | Material | Qty | Notes |
|---|---|---|---|
| `fit_test_oled_esp32.stl` | PETG | 1 | Test print, not part of the finished stand |
| `base_pi4.stl` **or** `base_pi5.stl` | PETG | 1 | They differ only in the position of the Ethernet opening |
| `top_stand.stl` | PETG | 1 | Tall, so use a brim |
| `pn532_tray.stl` | PETG | 1 | |
| `tray_pin_x2.stl` | PETG | **2** | |
| `oled_bracket.stl` | PETG | 1 | |
| `hdmi_grommet_TPU.stl` | TPU | 1 | |
| `foot_TPU_x4.stl` | TPU | **4** | |

Starting settings for PETG: 0.4 mm nozzle, 0.2 mm layers, 3 walls, 15–20 % infill, about 235 °C
nozzle and 75–80 °C bed. PETG is suggested over PLA because it copes better with the Pi's heat.

## Buy these

| Item | Qty | For |
|---|---|---|
| M3 heat-set insert, 6 mm long or less, for a 4.0 mm hole | 4 | Lid posts |
| M3 × 8 screw | 4 | Lid |
| M2.5 heat-set insert, 4.5 mm long or less, for a 3.6 mm hole | 4 | Pi mounts |
| M2.5 × 10 screw | 4 | Pi, only if your HAT's standoffs are female on both ends |
| M2.5 × 8 screw | 2 | OLED bracket (screws straight into the plastic) |
| Zip tie, 5 mm wide or less | 1 | HDMI strain relief |
| Short **right-angle** USB-A to USB-C cable | 1 | Pi to ESP32 |

If your inserts need a different hole size, change `m3_insert_d` or `m25_insert_d` and re-export.

## Check these first

1. **OLED window.** These modules vary. The window is 24 × 13.5 mm, and its center should sit about 11.9 mm below the top (header) edge of the board. On the module this was built for, the dark screen area runs from 4.5 to 19.5 mm below that edge. If yours differs, change `oled_win_dv`.
2. **HAT height.** Measure from the top of the Pi's board to the highest point of the HAT. It must be 30 mm or less.
3. **PN532 parts.** The tray leaves 3.4 mm in front of the board for its tallest component (usually the DIP switch) and 5 mm behind it for the headers.
4. **Read range.** Hold a tagged case about 6 mm from the reader's component side and confirm that it scans.

## Fit test

![Fit test pieces](renders/07_fit_test.png)

`fit_test_oled_esp32.stl` is two small pieces cut straight out of the base, so you can try the
tight spots without printing the whole thing. Use the same material and settings as the real
base, and print `oled_bracket.stl` and `pn532_tray.stl` along with it. Those two are final parts, so you can reuse them.

| Try this | It should | If it doesn't |
|---|---|---|
| ESP32 in the cradle, USB-C end toward the open end | Snap under all four hooks without forcing | Change `esp_tol` (gap around the board) |
| OLED in the pocket, header at the top | Sit flat, with the whole lit area visible in the window | Change `oled_win_dv` |
| Bracket behind the OLED | Hold it still with two M2.5 × 8 screws | Change `oled_frame_face` or `m25_tap_d` |
| PN532 in its tray, jumper plugs connected | Drop over both pegs and sit flat | Change `pn_w`, `pn_h`, `pn_holes` or `peg_d` |

If you change something, re-export and test again before printing the full base.

## Assemble

**Wire and test everything on the bench first**, using the [wiring guide](../README.md#wiring).

![Inside the base](renders/04_base_inside.png)

*Green: Pi and HAT. Blue: ESP32 and its jumper wires. White: OLED wiring. Yellow: plugs.*

1. **Inserts and feet.** Press the M3 inserts into the corner posts and the M2.5 inserts into the Pi mounts with a soldering iron. Push the TPU feet into the floor.
2. **Pi.** Put the microSD card in first, because you can't reach it from outside. Mount the Pi with its Ethernet end at the back.
   - Male-female standoffs screw into the inserts.
   - For female-female standoffs, run M2.5 × 10 screws up through the bottom of the base.
3. **HDMI.** Plug into **HDMI0**, the port next to USB-C. Zip-tie the cable to the post by the rear wall. Push it into the TPU grommet through the slit, then drop the grommet into its notch.
4. **ESP32.** Snap it into the cradle with the USB-C end facing back, then connect it to the Pi with the right-angle cable.
5. **OLED.** Peel off the screen film. Set the module in its pocket with the header at the top, and screw the bracket on behind it.
6. **PN532.** Set switch 1 **ON** and switch 2 **OFF**. Then set the board in the tray:

   ![Reader tray](renders/06_reader_tray.png)

   - The **component side faces up**, out of the tray. It ends up facing the DVD case.
   - The 8-pin header goes in the wide gap at the bottom, and the 4-pin header in the gap on the right.
   - The board sits over the two pegs. Fix it with a dab of hot glue on each peg. Don't use metal screws, because metal near the antenna shortens its range.
7. **Reader height.** Turn the top upside down and slide the tray, open side toward the DVD case, all the way into the backrest. Push one pin into each side of the backrest at the same height, then turn it upright so the tray rests on the pins. The middle holes put the reader at the center of the case. The others move it in 5 mm steps, up to 10 mm either way.
8. **Close it.** Feed the reader's wires down through the lid, connect them, and screw the lid on. The lid also clamps the HDMI grommet.

![Side section](renders/03_section_side.png)

*Side section: the reader in the backrest, the OLED in the front, the Pi in the base.*

**Tag placement:** put the NFC sticker at the center of the case's back cover, under the paper insert.

## Change it

[`magic_dvd_stand.scad`](magic_dvd_stand.scad) is parametric, with the main dimensions at the top.

| Variable | Default | What it sets |
|---|---|---|
| `lean` | 15 | Lean angle in degrees |
| `case_w`, `case_h`, `case_t` | 135, 190, 14 | Case size |
| `hat_env` + `hat_margin` | 16.5 + 5 (Pi 4), 25 + 5 (Pi 5) | Room above the Pi. For a taller HAT, raise `H` too. |
| `oled_win_w`, `oled_win_h`, `oled_win_dv` | 24, 13.5, 2.0 | OLED window size, and its height above the board's center |
| `pn_w`, `pn_h`, `pn_holes` | 42.8, 40.65 | PN532 size and mounting holes |
| `pn_front` | 3.4 | Room in front of the PN532 for its components |
| `grom_hole_d` | 4.4 | Grommet bore. Keep it a little smaller than your cable. |

The scripts need Bash, Python 3 and a recent OpenSCAD development snapshot (for the Manifold backend). `export.sh` also uses `admesh`.

```bash
./export.sh    # rebuild and validate every STL
./check.sh     # look for collisions; expect "OK (empty)" or a volume of 0.0
OPENSCAD=/path/to/openscad ./export.sh   # if yours isn't called openscad-nightly
```

`render.sh` makes the preview images.
