# Soundcore Q30 mode control for Fedora/Linux

Small userspace tool that sets the ambient sound mode on a Soundcore Q30
(Life Q30, model A3028) from Linux over Bluetooth RFCOMM.

The Q30 boots into Noise Cancelling. This kit provides a command-line tool, a
rofi menu, and an optional systemd user service that switches the headphones
to Normal automatically when they connect.

## Requirements

- Fedora with BlueZ (`bluetoothctl`)
- Python 3
- rofi for the menu
- libnotify for desktop notifications (optional)

```bash
sudo dnf install python3 bluez rofi libnotify
```

Pair the Q30 with the machine first and make sure it is connected.

## Install

From this directory:

```bash
./install.sh
```

The installer:

- copies `q30-mode` to `~/.local/bin/q30-mode`
- installs `q30-normal.service` in `~/.config/systemd/user/`
- creates `~/.local/share/applications/q30-mode.desktop`
- enables and starts the auto-Normal service

## Usage

```bash
q30-mode menu          # rofi picker: Normal / Noise Cancelling / Transparency
q30-mode normal
q30-mode anc
q30-mode transparency
q30-mode status        # mode, firmware, serial, battery
q30-mode watch         # set Normal on connect and keep watching
```

Bind `q30-mode menu` to a keyboard shortcut, or launch it from the application
menu as "Soundcore Q30 Mode".

The device is detected by its Bluetooth name containing `q30`. To force a
specific device, use `--mac` or set `Q30_MAC`:

```bash
q30-mode --mac AA:BB:CC:DD:EE:FF anc
Q30_MAC=AA:BB:CC:DD:EE:FF q30-mode status
```

## Auto-Normal service

`q30-normal.service` runs `q30-mode watch`. It sets the Q30 to Normal when it
connects to the machine, then waits for the next connection.

```bash
systemctl --user status q30-normal.service
systemctl --user restart q30-normal.service
systemctl --user disable --now q30-normal.service
```

## How it works

The Q30 exposes its control service on RFCOMM channel 6. The tool sends the
same `08 ee ...` set-sound-mode packets used by the Soundcore app:

- Normal: ambient sound off
- Noise Cancelling: Outdoor profile
- Transparency: fully transparent

It waits for the device's `09 ff ...` acknowledgement before reporting success.

## Troubleshooting

**No ACK / "control channel is probably held by your phone"**

The Soundcore app on your phone keeps the Q30 control channel open. Close it or
force-stop it, then retry. The phone's Bluetooth connection itself is fine; it
is the app that holds the channel.

**Q30 not found**

Pair the headphones first, or pass the MAC address with `--mac` / `Q30_MAC`.

**Q30 not connected**

Connect it from your Bluetooth settings or run `bluetoothctl connect <MAC>`.

**Menu does not open**

Install rofi with `sudo dnf install rofi`.

**Service did not start**

If the installer could not reach the systemd user manager, run:

```bash
systemctl --user daemon-reload
systemctl --user enable --now q30-normal.service
```

## Uninstall

```bash
systemctl --user disable --now q30-normal.service
rm -f ~/.local/bin/q30-mode
rm -f ~/.config/systemd/user/q30-normal.service
rm -f ~/.local/share/applications/q30-mode.desktop
systemctl --user daemon-reload
```

Tested with Soundcore Q30 firmware 05.24 on Fedora with BlueZ 5.87.
