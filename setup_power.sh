#!/bin/bash

# Configure Ubuntu Power Settings to prevent Logout/Suspend
# This ensures the screen can turn off, but the system stays running.

echo "Configuring Power Settings..."

# 1. Disable Suspend on AC Power
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing'

# 2. Disable Automatic Screen Lock
gsettings set org.gnome.desktop.screensaver lock-enabled false
gsettings set org.gnome.desktop.screensaver ubuntu-lock-on-suspend false

# 3. Disable Idle Activation (prevents logout)
gsettings set org.gnome.desktop.session idle-delay 0 # 0 = Never turn off screen automatically (optional, set to 300 for 5 mins)

# Note: If you WANT the screen to turn off but NOT logout, set idle-delay to e.g. 300
# But we must ensure 'lock-enabled' is false so it doesn't lock.
gsettings set org.gnome.desktop.session idle-delay 0

echo "Power settings updated:" 
echo "- Sleep on AC: Disabled"
echo "- Screen Lock: Disabled"
echo "- Screen Off Timeout: Never (0s)"
