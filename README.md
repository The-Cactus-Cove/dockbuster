# Dockbuster

**Put a DVD case on the stand and the movie plays.**

Dockbuster turns a shelf of DVD cases into a guest-proof movie library. Each case holds an
NFC sticker instead of a disc. Set a case on the dock, and Home Assistant finds the movie in
your Jellyfin library and plays it on the TV through a Raspberry Pi running Kodi. Nobody
touches a login screen, a streaming app, or the Jellyfin interface.

It was built for a short-term rental, but it works anywhere you want physical-media
simplicity on top of a Jellyfin server: a kids' room, a living room for a grandparent, or
anywhere else.

> **Status:** work in progress. The hardware and ESPHome firmware work. The Home Assistant
> automations are being finalized and will be added to [`home-assistant/`](home-assistant/).

## How it works

```mermaid
flowchart LR
    Case["DVD case<br/>(NFC tag)"] -->|placed on dock| Dock["Dock<br/>ESP32 + PN532 + OLED"]
    Dock -->|tag_scanned| HA["Home Assistant"]
    HA -->|look up title| JF["Jellyfin"]
    HA -->|Player.Open stream URL| Kodi["Raspberry Pi<br/>LibreELEC / Kodi"]
    JF -->|direct stream| Kodi
    Kodi -->|HDMI| TV["TV"]
    HA -->|show_playing / show_idle| Dock
```

1. The dock's ESP32 reads the case's tag and sends a `tag_scanned` event to Home Assistant.
2. Each tag is named after its movie in Home Assistant. Home Assistant searches Jellyfin for that title to get the item ID.
3. Home Assistant tells Kodi on the Pi to play `http://<jellyfin>/Videos/<id>/stream?static=true`.
4. The dock's OLED shows "Playing <title>" for a few seconds, then blanks. When the movie ends, it shows "Place a DVD case on the stand to play" again.

### Why a dedicated Pi instead of the TV's own apps?

- **Nothing to sign in to.** LibreELEC has no accounts and no app store. If you reset a smart TV between guests, a Jellyfin app on the TV loses its login. The Pi never does.
- **Casting to the TV itself is unreliable.** On the Roku TVs this was built for, AirPlay rejects URL playback (`POST /play` returns 404), and Home Assistant's Roku `play_media` fails. Kodi accepts a plain stream URL over its JSON-RPC API.
- **Kodi plays almost anything,** so Jellyfin streams the original file and never has to transcode.

## What you need

### Software
- [Home Assistant](https://www.home-assistant.io/) with the [ESPHome](https://esphome.io/) add-on or dashboard, and the [Kodi integration](https://www.home-assistant.io/integrations/kodi/)
- A [Jellyfin](https://jellyfin.org/) server with your movies, and a restricted user that can only see them
- [LibreELEC](https://libreelec.tv/) for the Pi

### Parts (per dock)

**Playback box**

| Part | Notes |
|---|---|
| Raspberry Pi 4 or 5 (2 GB or more) | Any Pi 3 or newer can play DVD rips. A Pi Zero isn't enough. |
| Power: an official Pi PSU, **or** a PoE+ HAT or PoE+ splitter (802.3at) | PoE gives you one cable, and lets you power-cycle the Pi remotely. For a Pi 5 splitter, get 5V/5A. |
| microSD card, 16–32 GB, A1-rated | Holds LibreELEC. |
| Micro-HDMI to HDMI cable | Both the Pi 4 and Pi 5 use micro-HDMI. |
| Cooling | A heatsink case is enough for video playback. The Pi 5 Active Cooler and the PoE+ HAT fan both work too. |
| Ethernet cable | Recommended over Wi-Fi for streaming. |

**Dock electronics**

| Part | What I used | Notes |
|---|---|---|
| ESP32 dev board | "Type-C D1 Mini NodeMCU ESP32" (ESP32-WROOM-32, CP210x USB) | Any ESP32 works. Adjust the pins if yours differs. Powered from the Pi's USB. |
| PN532 NFC module | AITRIP PN532 NFC V3 | The common red board. Set it to I2C mode. |
| 0.96" 128×64 SSD1306 OLED, I2C (4-pin) | ELEGOO 0.96" OLED | A 1.3" SH1106 also works with a one-line config change. |
| Short USB cable | | From the Pi to the ESP32. |
| Wire and pin headers | | Stranded hookup wire, color-coded. |
| Hot glue | | Strain relief where wires leave each board. |

**Tags and enclosure**

| Part | Notes |
|---|---|
| NTAG213 or NTAG215 stickers, about 25 mm round | One per DVD, plus spares. |
| 3D-printed stand | STLs, print settings and assembly steps are in [`cad/`](cad/). |
| Screws, heat-set inserts, zip tie | See the [stand's hardware list](cad/README.md#buy-these). |

## Wiring

Both I2C devices run on **3.3V**. Their boards pull SDA and SCL up to whatever voltage you
feed them, and the ESP32's pins are **not** 5V-tolerant.

Each device gets its **own I2C bus**, so no wire has to be split. Power is daisy-chained
through the PN532: the VCC and GND pins on its top 8-pin row are connected to the VCC and
GND on its 4-pin side header.

| ESP32 pin | PN532 side header | PN532 top row | OLED |
|---|---|---|---|
| 3.3V | VCC | VCC → | VCC |
| GND | GND | GND → | GND |
| GPIO21 | SDA | | |
| GPIO22 | SCL | | |
| GPIO16 | | | SDA |
| GPIO17 | | | SCL |

```
ESP32 (inner rows)    3.3V   GND    IO21   IO22   IO16   IO17
                      │      │      │      │      │      │
PN532 side header     VCC    GND    SDA    SCL    │      │
  (internally linked) │      │                    │      │
PN532 top row         VCC    GND                  │      │
                      │      │                    │      │
OLED                  VCC    GND                  SDA    SCL
```

### Gotchas
- **PN532 mode switches:** for I2C, set switch 1 **ON** and switch 2 **OFF**. The table is printed on the board.
- **The pin order differs between boards.** These OLEDs are usually labeled GND VCC **SCL SDA**, and the PN532 is labeled GND VCC **SDA SCL**. Wire by label, not by position.
- **D1 Mini–style ESP32 boards have two rows of holes per side.** The inner rows (white silkscreen) and the outer rows are *different* pins, not copies. Every pin used here is on the inner rows.
- **OLED address:** leave the jumper on the back at `0x78`. ESPHome calls this `0x3C`.
- **Keep the NFC antenna clear of metal,** including the Pi, the fan, and brackets. Route wires behind the board, not across the antenna. Read range is only about 2–4 cm, so give the case a fixed resting spot right over the antenna.
- **Why not wire the reader to the Pi?** The Pi's I2C has a clock-stretching bug that makes the PN532 flaky. LibreELEC also isn't built for custom services. ESPHome on an ESP32 avoids both problems.

### Soldering tips
- Solder one pin of each header first, check that the header is straight, then do the rest.
- For a permanent build, solder wires straight onto the header pins or into the holes. Dupont jumpers can work loose inside an enclosure.
- **Test everything on the bench before it goes into the stand.**

## Build guide

### 1. Playback box
Follow [`docs/libreelec-setup.md`](docs/libreelec-setup.md). It covers flashing, lockdown
settings, a restricted Jellyfin token, and a manual playback test. Get a movie playing with
the `curl` test before you move on.

### 2. Dock firmware (ESPHome)
1. Copy [`esphome/`](esphome/) into your ESPHome config folder.
2. Copy `secrets.example.yaml` to `secrets.yaml` and fill it in. Generate the API key with `openssl rand -base64 32`.
3. Rename or copy `living-room-dvd-reader.yaml` for your dock. Each dock needs its own `name`, `friendly_name`, and API key secret. All shared config lives in [`common/dvd-dock.yaml`](esphome/common/dvd-dock.yaml).
4. Flash the first time over USB.
   - On Linux, if the browser flasher can't open the serial port, add your user to the serial group and log back in: `uucp` on Arch-based distros, `dialout` on Debian/Ubuntu. If `brltty` is installed, it can also grab CP210x adapters.
5. Check the boot log. The I2C scan should find `0x24` on `bus_nfc` and `0x3C` on `bus_oled`.
6. Adopt the device in Home Assistant. Then, under **Settings → Devices & services → ESPHome → (your dock) → Configure**, turn on **Allow the device to perform Home Assistant actions**. Tag scans need this.

The dock gives Home Assistant:

| Entity / action | Purpose |
|---|---|
| `switch` OLED screen | Turns the display on and off. Use it to fight burn-in, for example by switching it off overnight. Tags still work while it's off. |
| `number` OLED brightness | 5–100 %. Lower brightness slows burn-in. |
| `esphome.<name>_show_playing` (`movie: string`) | Shows "Playing <movie>" for 5 seconds, then blanks the screen. |
| `esphome.<name>_show_idle` | Shows "Place a DVD case on the stand to play". |

To reduce burn-in, the idle text also shifts by one pixel each minute.

### 3. Home Assistant
Coming soon. See [`home-assistant/`](home-assistant/).

### 4. Tagging your library
1. Stick an NFC tag at the center of the DVD case's back cover, behind the paper insert, where it lines up with the reader.
2. Set the case on the dock. The tag appears in Home Assistant under **Settings → Tags**.
3. Rename the tag to the movie's **exact** title as it appears in Jellyfin.

Because the movie is looked up by name, tags keep working if Jellyfin rebuilds its library
and item IDs change.

## Repository layout

```
esphome/
  common/dvd-dock.yaml          shared dock config (ESPHome package)
  living-room-dvd-reader.yaml   example per-dock file: name + API key
  secrets.example.yaml          copy to secrets.yaml (git-ignored)
home-assistant/                 automations, scripts, rest_command (coming soon)
docs/libreelec-setup.md         playback box setup
cad/                            3D-printable stand: STLs, OpenSCAD source, build guide
photos/                         build photos
```

## License

[MIT](LICENSE)
