#!/bin/bash
# M5Stick discovery script - run this in terminal

echo "=== USB Devices ==="
lsusb

echo ""
echo "=== Kernel messages (plug in M5Stick now) ==="
dmesg | grep -i "usb\|tty\|serial\|ch34" | tail -30

echo ""
echo "=== TTY Devices ==="
ls -la /dev/ttyUSB* /dev/ttyACM* /dev/tty.wch* 2>/dev/null || echo "No USB serial devices"

echo ""
echo "=== Serial by-id ==="
ls -la /dev/serial/by-id/ 2>/dev/null

echo ""
echo "=== User groups ==="
groups