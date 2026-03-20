#!/usr/bin/env python3
import evdev
import time
import subprocess
import sys
import os

# Configuration
DOUBLE_TAP_INTERVAL = 0.5  # Seconds between taps to count as double tap
REQUIRED_TAPS = 2

def wake_screen():
    """Wakes the screen using dbus (confirmed working)"""
    # Ensure DISPLAY is set
    env = os.environ.copy()
    if "DISPLAY" not in env:
        env["DISPLAY"] = ":0"
    
    msg = "Double tap detected! Waking screen..."
    print(msg)
    try:
        with open(os.path.expanduser("~/.local/share/wake_service.log"), "a") as f:
            f.write(f"[{time.strftime('%Y-%m-%d %H:%M:%S')}] {msg}\n")
    except:
        pass

    try:
        # Confirmed working command
        subprocess.run([
            'dbus-send', '--session', '--dest=org.gnome.ScreenSaver',
            '--type=method_call', '/org/gnome/ScreenSaver',
            'org.gnome.ScreenSaver.SetActive', 'boolean:false'
        ], env=env, check=False)
        
    except Exception as e:
        print(f"Error waking screen: {e}")

def find_touch_device():
    """Finds the first input device with 'touch', 'screen', or 'ts' in the name"""
    devices = [evdev.InputDevice(path) for path in evdev.list_devices()]
    for device in devices:
        name = device.name.lower()
        if 'touch' in name or 'screen' in name or 'ts' in name:
            return device.path
    return None

def main():
    # Logging
    log_file = os.path.expanduser("~/.local/share/wake_service.log")
    
    def log(msg):
        timestamp = time.strftime("%Y-%m-%d %H:%M:%S")
        entry = f"[{timestamp}] {msg}"
        print(entry)
        try:
            with open(log_file, "a") as f:
                f.write(entry + "\n")
        except:
            pass

    log("Service started.")
    
    device_path = find_touch_device()
    if not device_path:
        log("No touch device found automatically with 'touch' or 'screen' in name.")
        log("Listing all devices for debugging:")
        try:
            for path in evdev.list_devices():
                dev = evdev.InputDevice(path)
                log(f"Found: {path} - {dev.name}")
                # Fallback: Try to use the first event device that looks like a touchscreen if exact match fails
                # This is risky but better than nothing for now
        except Exception as e:
            log(f"Error listing devices: {e}")
        
        log("Please edit the script to hardcode the device path if needed.")
        sys.exit(1)

    log(f"Monitoring device: {device_path}")
    device = evdev.InputDevice(device_path)
    
    last_tap_time = 0
    tap_count = 0

    # Grab the device to ensure we get events even if screen is off? 
    # Actually, we probably don't want to grab it exclusively as it breaks normal usage.
    # We just want to listen.
    
    try:
        for event in device.read_loop():
            if event.type == evdev.ecodes.EV_KEY and event.code == evdev.ecodes.BTN_TOUCH:
                if event.value == 1: # Touch down
                    current_time = time.time()
                    
                    if current_time - last_tap_time < DOUBLE_TAP_INTERVAL:
                        tap_count += 1
                    else:
                        tap_count = 1
                    
                    last_tap_time = current_time
                    
                    if tap_count >= REQUIRED_TAPS:
                        wake_screen()
                        tap_count = 0 # Reset
                        
    except KeyboardInterrupt:
        pass
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    main()
