# Ubuntu Auto-login and Startup Setup

This folder contains files to configure Ubuntu to:
1.  Automatically log in a user.
2.  Open Firefox to `localhost:9090` in **Full Screen (Kiosk) Mode**.
3.  **Prevent Logout/Suspend** (Screen turns off but system runs).
4.  **Wake Screen on Double Tap**.

## Quick Install (Recommended)

You can run the provided script to set everything up automatically:

1.  Open a terminal in this folder.
2.  Make the script executable:
    ```bash
    chmod +x install.sh
    ```
3.  Run it:
    ```bash
    ./install.sh
    ```
4.  Reboot:
    ```bash
    sudo reboot
    ```

## Manual Installation

If you prefer to do it manually, follow the steps below.

## 1. Enable Auto-login

1.  Open `gdm3_custom.conf` and replace `[YOUR_USERNAME]` with your actual Ubuntu username.
2.  Backup your existing configuration:
    ```bash
    sudo cp /etc/gdm3/custom.conf /etc/gdm3/custom.conf.bak
    ```
3.  Copy the new configuration:
    ```bash
    sudo cp gdm3_custom.conf /etc/gdm3/custom.conf
    ```
    *Note: If you are using a display manager other than GDM3 (like LightDM), this step will differ.*

    **That's it!** The next time you restart, the computer will log in as `admin` automatically.

## 2. Enable Firefox Startup

You can use **either** the Systemd Service method OR the Autostart Desktop method. The **Autostart Desktop method (Option B)** is generally more reliable for GUI applications.

### Option A: Systemd User Service

1.  Create the systemd user directory if it doesn't exist:
    ```bash
    mkdir -p ~/.config/systemd/user/
    ```
2.  Copy the service file:
    ```bash
    cp open-firefox.service ~/.config/systemd/user/
    ```
3.  Reload systemd and enable the service:
    ```bash
    systemctl --user daemon-reload
    systemctl --user enable open-firefox.service
    systemctl --user start open-firefox.service
    ```
    *Note: Ensure your user session is allowed to linger if you want it to run without an active session, though for a GUI app, it usually needs the active graphical session.*

### Option B: XDG Autostart (Recommended)

1.  Create the autostart directory if it doesn't exist:
    ```bash
    mkdir -p ~/.config/autostart/
    ```
2.  Copy the desktop file:
    ```bash
    cp open-firefox.desktop ~/.config/autostart/
    ```
3.  Make it executable (optional but good practice):
    ```bash
    chmod +x ~/.config/autostart/open-firefox.desktop
    ```

## 3. Reboot

Reboot your machine to test:
```bash
sudo reboot
```

## 4. How to Verify (Before Rebooting)

You can test if the Firefox startup command works before rebooting:

1.  **Test the Command**:
    Open a terminal and run:
    ```bash
    /usr/bin/firefox --kiosk http://localhost:9090
    ```
    If Firefox opens to the correct page, the command is correct.

2.  **Test the Desktop Entry (If using Option B)**:
    You can simulate the autostart by running:
    ```bash
    gtk-launch open-firefox.desktop
    ```
    (Note: This requires the file to be in `~/.config/autostart/` or `/usr/share/applications/`)

3.  **Verify Auto-login**:
    There is no easy way to test auto-login without logging out or rebooting. Ensure the `[daemon]` section in `/etc/gdm3/custom.conf` looks exactly like this (with your username):
    ```ini
    [daemon]
    AutomaticLoginEnable=True
    AutomaticLogin=your_username
    ```

## Troubleshooting Wake Service

If double-tap to wake is not working:

1.  **Check Permissions**: Ensure you ran the install script which adds your user to the `input` group. You might need to logout and login again for this to take effect.
2.  **Check Logs**: View the log file at `~/.local/share/wake_service.log`.
    ```bash
    cat ~/.local/share/wake_service.log
    ```
3.  **Find Device**: If the log says "No touch device found", run this command to see your devices:
    ```bash
    python3 ~/.local/bin/double_tap_wake.py
    ```
    It will list all devices. Find your touchscreen (e.g., `/dev/input/event3`) and edit the script `~/.local/bin/double_tap_wake.py` to manually set `device_path = '/dev/input/eventX'`.
