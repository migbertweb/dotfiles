#!/bin/sh
# Unbind xhci to avoid usb_dev_suspend -16 on ThinkPad T480
XHCI="0000:00:14.0"
case $1/$2 in
  pre/*)
    if [ -e /sys/bus/pci/drivers/xhci_hcd/unbind ]; then
      echo "$XHCI" > /sys/bus/pci/drivers/xhci_hcd/unbind 2>/dev/null || true
    fi
    ;;
  post/*)
    if [ -e /sys/bus/pci/drivers/xhci_hcd/bind ]; then
      echo "$XHCI" > /sys/bus/pci/drivers/xhci_hcd/bind 2>/dev/null || true
    fi
    ;;
esac
