---
name: linux-suspend-debugging
description: "Diagnose Linux suspend failures and USB PM EBUSY errors. Use when systemctl suspend fails, journal shows usb_dev_suspend returns -16, PM: Some devices failed to suspend, or suspend immediately resumes on Arch/CachyOS/Hyprland laptops."
version: 1.1.0
author: Viernes
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [devops, linux, power-management]
---

# Linux Suspend Debugging

## When to Use
Use when `systemctl suspend` fails, journal shows `usb_dev_suspend returns -16`, `PM: Some devices failed to suspend`, or suspend immediately resumes on Arch/CachyOS/Hyprland laptops.

## Scope
System suspend to RAM / deep sleep / s2idle failures on Arch/CachyOS/Hyprland laptops with USB devices blocking PM.

## Procedure

1. Reproduce and capture kernel PM logs
   ```bash
   journalctl -k --since "10 minutes ago" | grep -Ei "suspend|usb_dev_suspend|PM:"
   ```
   Look for `usb usbX: PM: dpm_run_callback(): usb_dev_suspend returns -16` and `PM: Some devices failed to suspend`.

2. Map USB topology
   ```bash
   lsusb -t
   ```

3. Inspect sysfs power state
   ```bash
   for d in /sys/bus/usb/devices/*; do
     [ -f "$d/idVendor" ] && [ -f "$d/power/control" ] && \
     echo "$d $(cat $d/idVendor):$(cat $d/idProduct) $(cat $d/power/control)"
   done
   ```

4. Identify blocking candidates
   * Devices with no driver: `lsusb -v` shows `Driver=[none]` and class 255 Vendor Specific
   * Fingerprint readers 06cb:009a on ThinkPad T480
   * ESP32 / JTAG / cdc_acm devices left open
   * Remote Wakeup enabled

5. Hypothesis test
   * Unplug suspect devices and retry `systemctl suspend`
   * Or force `echo on > /sys/bus/usb/devices/<path>/power/control` and disable wakeup

6. Persist fix via udev
   See references/udev-usb-suspend.rules.example
   ```bash
   sudo udevadm control --reload-rules && sudo udevadm trigger
   ```

7. Optional xhci unbind workaround for controller-level EBUSY
   See references/xhci-suspend.sh.example
   Place in `/usr/lib/systemd/system-sleep/` and make executable.

## Example: ThinkPad T480 CachyOS
* Devices: 06cb:009a Synaptics Metallica MIS fingerprint, driver [none]; 303a:1001 Espressif JTAG
* See references/thinkpad-t480-usb-devices.md for device details and mitigations.
* Fix applied:
  * /etc/udev/rules.d/99-usb-suspend.rules with power/control=on, power/wakeup=disabled for both IDs
  * /usr/lib/systemd/system-sleep/xhci-suspend.sh unbind/rebind 0000:00:14.0 xhci_hcd pre/post sleep
* Result: systemctl suspend works; lid close still requires logind/Hyprland debounce.

## Pitfalls
* Do not blame the root hub `usb usbX` shown in the log. The error propagates from a child device returning EBUSY. Trace to child first.
* Do not change kernel xhci quirks before confirming a child device is busy.
* `usbcore.autosuspend=-1` disables runtime autosuspend but does not prevent system suspend failures from drivers returning EBUSY.
* Lid close path is different from `systemctl suspend`. Logind/Hyprland may re-trigger suspend after resume.
