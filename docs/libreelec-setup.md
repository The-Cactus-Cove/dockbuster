# Playback box: LibreELEC / Kodi setup

These steps were tested with LibreELEC 12.2.1 (Kodi 21.3 "Omega"). Kodi is used as a plain
player, with no Jellyfin add-on and no streaming apps. Home Assistant sends it a stream URL.
That leaves guests nothing to sign in to and nothing to break.

Throughout this guide, `<jellyfin>` means your Jellyfin server's address (for example
`192.168.1.10:8096`) and `<pi>` means the Pi's IP address.

## 1. Flash and first-run wizard
1. Flash LibreELEC to the microSD card with the official LibreELEC USB-SD Creator or Raspberry Pi Imager.
2. Boot the Pi connected to the TV and to Ethernet.
3. In the wizard:
   - **Hostname:** something like `dockbuster-living-room`
   - **SSH:** on. Afterwards, SSH in as `root` (default password `libreelec`) and run `passwd` to change it.
   - **Samba:** off

## 2. Network
- Give the Pi a fixed IP, either with a DHCP reservation on your router or a static IP.
- If you use VLANs, an IoT or media VLAN works well. Make sure that:
  - the Pi can reach Jellyfin (TCP 8096), and
  - Home Assistant can reach the Pi (TCP 8080 for HTTP/JSON-RPC and TCP 9090 for the websocket).

## 3. LibreELEC Configuration add-on
- Updates → Automatic updates: **Manual**. Nothing changes in the middle of a guest's stay.

## 4. Kodi settings
First, set the settings level (bottom left of the Settings screen) to **Expert**.

| Setting | Value | Why |
|---|---|---|
| Services → Control → Allow remote control via HTTP | On, port 8080, with a username and password | Home Assistant and the playback API |
| Services → Control → Allow remote control from applications on other systems | On | Home Assistant's Kodi integration (port 9090) |
| System → Input → Peripherals → CEC adapter → Switch source to this device on startup | On | |
| … → Devices to power off when Kodi exits | None | |
| … → When the TV is switched off | Ignore | Kodi keeps running |
| Player → Videos → Adjust display refresh rate | On start/stop | Smooth playback of 24p movies |
| Interface → Skin → Configure skin → Main menu items | Hide everything guests don't need | |
| System → Add-ons → Unknown sources | Off | |
| Profiles → General → Master lock | Set a code. Lock Settings and the Add-on manager. | Do this last |

After setting up CEC, check whether your TV's remote can drive Kodi's menus and playback.

## 5. A Jellyfin token for playback
Create a **restricted Jellyfin user** that can only see your movie library. Don't put a
Jellyfin **API key** in stream URLs, because API keys have admin rights and Kodi can show
the URL on its info screen. Use an access token for the restricted user instead:

```bash
curl -s -X POST http://<jellyfin>/Users/AuthenticateByName \
  -H 'Content-Type: application/json' \
  -H 'Authorization: MediaBrowser Client="Dockbuster", Device="dockbuster", DeviceId="dockbuster-1", Version="1.0"' \
  -d '{"Username":"<restricted user>","Pw":"<password>"}'
```

Copy the `AccessToken` value from the response.

## 6. Test playback by hand
Find a movie's item ID: it's the `id=` part of the movie's URL in the Jellyfin web UI. Then:

1. **Check the URL in VLC** on any computer:
   `http://<jellyfin>/Videos/<itemId>/stream?static=true&api_key=<AccessToken>`
   `static=true` sends the original file without transcoding. Kodi plays DVD-rip formats natively.
2. **Ask Kodi to play it:**
   ```bash
   curl -s -u kodi:<password> -H 'Content-Type: application/json' \
     -d '{"jsonrpc":"2.0","id":1,"method":"Player.Open","params":{"item":{"file":"<URL from step 1>"}}}' \
     http://<pi>:8080/jsonrpc
   ```
   The response should be `{"result":"OK"}`, and the movie should start on the TV. This
   is the same call Home Assistant makes when a case is placed on the dock.

## Known gap
Kodi's Power menu lets a guest shut the Pi down. If you power the Pi over PoE, you can
power-cycle its switch port, either from your switch's controller or from Home Assistant,
to bring it back.
