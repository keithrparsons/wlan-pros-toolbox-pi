# WLAN Pros Toolbox for WLAN Pi

Run the free [WLAN Pros Toolbox](https://toolbox.wlanpros.com) directly on your own WLAN Pi. A community installer for people who want it now.

This is an **interim community installer**, not a fork and not a rebranded image. The official flashable-image path is being worked out with the WLAN Pi project. This kit installs the Toolbox **additively** onto a Pi you already own: it removes nothing from stock WLAN Pi, leans on `wlanpi-core`, and actually repairs the stock image's Wi-Fi scan path along the way.

## What you get

The Toolbox web app served from your Pi at `http://<pi-ip>:8080/`, with the network tools that need raw sockets (nearby-AP scan, ping, traceroute, DNS lookup, and the Test My Connection front door) running on the Pi itself through a local backend.

## Requirements

- A WLAN Pi on a stock WLAN Pi OS image. Verified against **OS 3.4.4 on an R4**.
- SSH or console access to the Pi.

## Install (one line)

On the Pi, over SSH or console:

```bash
curl -fsSL https://raw.githubusercontent.com/keithrparsons/wlan-pros-toolbox-pi/main/pi-install.sh | sudo bash
```

This downloads the latest release bundle, runs the hosting kit's installer, and prints the URL to open. Then open `http://<pi-ip>:8080/` in a browser.

## Install manually

If you would rather not pipe a script to `sudo`, do it by hand:

1. Download the latest `wlanpros-toolbox-on-pi.zip` from [Releases](../../releases).
2. Copy it to the Pi and unzip, then run the installer from inside `pi-hosting-kit`, pointing it at the web build:

   ```bash
   cd wlanpros-toolbox-on-pi/pi-hosting-kit
   sudo ./install.sh ../toolbox-web
   ```

3. Open `http://<pi-ip>:8080/` in a browser.

Full steps are in `INSTALL.txt` inside the download.

## Notes

- The default install serves **plain HTTP with no authentication**, intended for your own device on your own LAN. Do not expose port 8080 to the internet.
- Do **not** pass `--image-prep`. That flag is the destructive golden-image build path (it strips sudo, forces key-only SSH, turns on TLS and auth, and wipes secrets) and is not what you want for a normal install. The one-line installer never passes it.

## Credit

Built on the open-source [wlanpi-core](https://github.com/WLAN-Pi/wlanpi-core) project. The Toolbox is free on iOS, Android, macOS, Windows, and the web, with no account and no telemetry — see [toolbox.wlanpros.com](https://toolbox.wlanpros.com).
