#!/bin/bash

# Ubuntu Auto-login and Firefox Startup Installer

echo "Starting installation..."

# 1. Configure Auto-login
echo "Configuring Auto-login for user 'admin'..."
# Backup existing config
if [ -f /etc/gdm3/custom.conf ]; then
    sudo cp /etc/gdm3/custom.conf /etc/gdm3/custom.conf.bak
    echo "Backed up /etc/gdm3/custom.conf to /etc/gdm3/custom.conf.bak"
fi

# Copy new config
# Assuming the script is run from the same directory as the files
sudo cp gdm3_custom.conf /etc/gdm3/custom.conf
echo "Auto-login configured."

# 2. Configure Firefox Autostart (Using Desktop Entry method)
echo "Configuring Firefox Autostart..."
mkdir -p ~/.config/autostart/
cp open-firefox.desktop ~/.config/autostart/
chmod +x ~/.config/autostart/open-firefox.desktop
echo "Firefox autostart configured."

# 3. Configure Power Settings
echo "Configuring Power Settings (No Sleep/Logout)..."
chmod +x setup_power.sh
./setup_power.sh

# 4. Install Double Tap Wake Service
echo "Installing Double Tap Wake Service..."

# Ensure user is in 'input' group to read device events
echo "Adding user '$USER' to 'input' group..."
sudo usermod -a -G input $USER

# Check for python3-evdev
if ! dpkg -s python3-evdev >/dev/null 2>&1; then
    echo "Installing python3-evdev..."
    sudo apt-get update && sudo apt-get install -y python3-evdev
fi

# Check for xset (x11-xserver-utils)
if ! command -v xset &> /dev/null; then
    echo "Installing x11-xserver-utils (for xset)..."
    sudo apt-get install -y x11-xserver-utils
fi

mkdir -p ~/.local/bin
cp double_tap_wake.py ~/.local/bin/
chmod +x ~/.local/bin/double_tap_wake.py

mkdir -p ~/.config/systemd/user/
cp wake-on-touch.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable wake-on-touch.service
systemctl --user start wake-on-touch.service
echo "Wake service installed."

echo "Installation complete! Please reboot your machine to verify."
echo "Run: sudo reboot"
