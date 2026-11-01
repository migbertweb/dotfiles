# ThinkPad T480 USB devices known to block suspend

## Fingerprint reader
- VID:PID 06cb:009a
- Name: Synaptics Metallica MIS Touch Fingerprint Reader
- Class: 255 Vendor Specific
- Driver: [none]
- Sysfs: /sys/bus/usb/devices/1-9
- Mitigation: power/control=on, power/wakeup=disabled via udev

## Espressif JTAG / serial debug
- VID:PID 303a:1001
- Name: Espressif USB JTAG/serial debug unit
- Interfaces: cdc_acm, CDC Data, Vendor Specific
- Driver: cdc_acm
- Sysfs: /sys/bus/usb/devices/1-4.2.3
- Mitigation: power/control=on, power/wakeup=disabled via udev

## xHCI controller
- PCI: 0000:00:14.0
- Driver: xhci_hcd
- Workaround: unbind/bind in systemd/system-sleep if controller EBUSY persists after child devices fixed.

Notes:
- Kernel cmdline usbcore.autosuspend=-1 already present on this system.
- Lid close suspend is handled by logind/Hyprland, different code path from systemctl suspend.
