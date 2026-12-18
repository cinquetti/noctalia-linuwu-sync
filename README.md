# Linuwu RGB Sync

A lightweight Noctalia plugin that synchronizes the keyboard RGB backlight with the active primary color of your wallpaper-generated theme.

It connects [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell) and [Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense), automatically updating the keyboard's four RGB zones whenever the primary theme color changes.

## Features

- Automatically detects changes to Noctalia's primary color.
- Synchronizes all four keyboard RGB zones.
- Applies the current primary color when the plugin starts.
- Checks for color changes every second.
- Avoids unnecessary writes when the color remains unchanged.
- Lightweight background service with no graphical interface.

## Requirements

- [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell) with Plugin API 31 or newer.
- [Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense) installed and loaded.
- An Acer laptop with a supported four-zone RGB keyboard.
- `sudo` and `tee`.

## Installation

### 1. Install Linuwu-Sense

Follow the installation instructions in the [Linuwu-Sense repository](https://github.com/0x7375646F/Linuwu-Sense).

Make sure the kernel module is loaded and the following sysfs interface exists:

```text
/sys/module/linuwu_sense/drivers/platform:acer-wmi/acer-wmi/four_zoned_kb/per_zone_mode
```

### 2. Configure sudo permissions

The plugin uses `sudo -n tee` to write RGB values to the keyboard's sysfs interface without an interactive password prompt.

Create a dedicated sudoers file:

```bash
sudo visudo -f /etc/sudoers.d/linuwu-rgb
```

Add the following rule, replacing `YOUR_USERNAME` with your Linux username:

```sudoers
YOUR_USERNAME ALL=(root) NOPASSWD: /usr/bin/tee /sys/module/linuwu_sense/drivers/platform\:acer-wmi/acer-wmi/four_zoned_kb/per_zone_mode
```

Validate the configuration:

```bash
sudo visudo -c -f /etc/sudoers.d/linuwu-rgb
```

### 3. Install the plugin

Clone or copy this repository into your local Noctalia plugins directory:

```bash
mkdir -p ~/.local/share/noctalia/plugins

git clone https://github.com/YOUR_USERNAME/linuwu-rgb-sync.git \
    ~/.local/share/noctalia/plugins/linuwu-rgb-sync
```

Open Noctalia Settings, navigate to **Plugins**, find **Linuwu RGB Sync**, and enable it.

## How It Works

The plugin runs as a Noctalia background service.

1. Reads the active primary color using `noctalia.getColor("primary")`.
2. Checks for changes every second.
3. Converts the hexadecimal color into the format expected by Linuwu-Sense.
4. Writes the same color to all four keyboard zones using the `per_zone_mode` sysfs interface.
5. Only applies the color when it changes.

For example, a primary color of `#4287F5` produces:

```text
4287f5,4287f5,4287f5,4287f5,100
```

## Notes

- The plugin does not modify Noctalia or Linuwu-Sense source code.
- Linuwu-Sense must be loaded before RGB synchronization can work.
- If the kernel module is reinstalled or updated, the plugin should continue working as long as the sysfs interface path remains unchanged.
- If the module is unavailable, the RGB update will fail and the service will retry on subsequent checks.
- The sudoers rule grants passwordless access to the specified `tee` command and sysfs path. Review it before installation.

## References

- [Noctalia Shell](https://github.com/noctalia-dev/noctalia-shell)
- [Noctalia Plugin Documentation](https://docs.noctalia.dev/noctalia/v5.8.0/plugins/)
- [Noctalia Plugin Development](https://docs.noctalia.dev/noctalia/v5.8.0/plugins/development/)
- [Linuwu-Sense](https://github.com/0x7375646F/Linuwu-Sense)

## License

MIT