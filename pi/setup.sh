#!/bin/bash
# Trinity Tech VIN check handheld: one-time setup on a Raspberry Pi 5
# running Raspberry Pi OS (64-bit, with desktop), logged in as the normal user.
#   curl -fsSL https://raw.githubusercontent.com/thanush-claude/vin-check/main/pi/setup.sh | bash
# Optional LTE: pass your carrier's APN, e.g.  ... | bash -s -- ltemobile.apn
set -euo pipefail
APN="${1:-}"
APP=/opt/vin-check
U="$(id -un)"

echo "== Packages"
sudo apt-get update -y
sudo apt-get install -y git chromium-browser modemmanager network-manager unclutter || \
sudo apt-get install -y git chromium modemmanager network-manager unclutter

echo "== App copy on the device (works with no network)"
if [ -d "$APP/.git" ]; then sudo git -C "$APP" pull --ff-only || true
else sudo git clone --depth 1 https://github.com/thanush-claude/vin-check.git "$APP"; fi
sudo chown -R "$U" "$APP"

echo "== Local web server on 127.0.0.1:8080"
sudo tee /etc/systemd/system/vin-check-web.service >/dev/null <<UNIT
[Unit]
Description=VIN check local web server
After=local-fs.target
[Service]
User=$U
ExecStart=/usr/bin/python3 -m http.server 8080 --bind 127.0.0.1 --directory $APP
Restart=always
[Install]
WantedBy=multi-user.target
UNIT

echo "== Pull app and list updates every 15 minutes when online"
sudo tee /etc/systemd/system/vin-check-update.service >/dev/null <<UNIT
[Unit]
Description=Update VIN check app from GitHub
Wants=network-online.target
After=network-online.target
[Service]
Type=oneshot
User=$U
ExecStart=/usr/bin/git -C $APP pull --ff-only --quiet
UNIT
sudo tee /etc/systemd/system/vin-check-update.timer >/dev/null <<UNIT
[Unit]
Description=Update VIN check app every 15 minutes
[Timer]
OnBootSec=2min
OnUnitActiveSec=15min
[Install]
WantedBy=timers.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now vin-check-web.service vin-check-update.timer

echo "== Full-screen app at power-on"
FLAGS="--kiosk --noerrdialogs --disable-infobars --disable-session-crashed-bubble --autoplay-policy=no-user-gesture-required --check-for-update-interval=31536000"
URL="http://localhost:8080/?device=handheld"
BROWSER="$(command -v chromium-browser || command -v chromium)"
mkdir -p ~/.config/labwc
AUTO=~/.config/labwc/autostart
touch "$AUTO"; sed -i '/vin-check/d' "$AUTO"
echo "unclutter -idle 3 & # vin-check" >> "$AUTO"
echo "$BROWSER $FLAGS $URL & # vin-check" >> "$AUTO"

echo "== Mobile data (LTE), used only when Wi-Fi isn't there"
if [ -n "$APN" ]; then
  sudo nmcli connection delete lte >/dev/null 2>&1 || true
  sudo nmcli connection add type gsm ifname '*' con-name lte apn "$APN" \
       connection.autoconnect yes ipv4.route-metric 700 ipv6.route-metric 700
fi
# Wi-Fi keeps the default (lower) metric, so it wins whenever it's in range.

echo "== Never blank the screen; let the app keep the scanner in focus"
sudo raspi-config nonint do_blanking 1 || true

echo "Done. Reboot, then enter the team passcode once on the device."
