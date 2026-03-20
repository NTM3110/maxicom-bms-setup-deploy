#!/bin/bash

# Uninstall Script for Ubuntu Setup

echo "Starting uninstallation..."

# 1. Remove Auto-login
echo "Restoring original GDM configuration..."
if [ -f /etc/gdm3/custom.conf.bak ]; then
    sudo cp /etc/gdm3/custom.conf.bak /etc/gdm3/custom.conf
    echo "Restored /etc/gdm3/custom.conf from backup."
else
    echo "Backup file /etc/gdm3/custom.conf.bak not found."
    echo "Disabling auto-login manually..."
    # Comment out AutomaticLogin lines if backup doesn't exist
    sudo sed -i 's/^AutomaticLoginEnable=True/#AutomaticLoginEnable=True/' /etc/gdm3/custom.conf
    sudo sed -i 's/^AutomaticLogin=/#AutomaticLogin=/' /etc/gdm3/custom.conf
fi

# 2. Remove Firefox Autostart
echo "Removing Firefox Autostart..."
rm -f ~/.config/autostart/open-firefox.desktop
rm -f ~/.config/systemd/user/open-firefox.service
echo "Firefox autostart removed."

# 3. Remove Wake Service
echo "Removing Wake Service..."
systemctl --user stop wake-on-touch.service
systemctl --user disable wake-on-touch.service
rm -f ~/.config/systemd/user/wake-on-touch.service
systemctl --user daemon-reload
rm -f ~/.local/bin/double_tap_wake.py
echo "Wake service removed."

# 4. Remove User from Input Group (Optional - usually safe to leave)
# echo "Removing user from input group..."
# sudo gpasswd -d $USER input

echo "Uninstallation complete. Please reboot to apply changes."
echo "Run: sudo reboot"
