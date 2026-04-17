#!/bin/bash
# M5Stick upload script - attempts to flash firmware

cd "$(dirname "$0")/m5stick"

echo "=== Looking for M5Stick ==="

# Try to find any USB serial device
for dev in /dev/ttyUSB* /dev/ttyACM* /dev/tty.wch* /dev/cu.*; do
    if [ -e "$dev" ]; then
        echo "Found: $dev"
    fi
done

# Check PlatformIO available ports
echo ""
echo "=== PlatformIO Ports ==="
pio device list 2>/dev/null | head -20

# Try upload - PlatformIO might auto-detect
echo ""
echo "=== Attempting Upload ==="
echo "Make sure M5Stick is in bootloader mode:"
echo "  1. Unplug USB"
echo "  2. Hold button B (bottom)"
echo "  3. Plug in USB while holding"
echo "  4. Release button after 3 seconds"
echo ""
echo "Then run: cd m5stick && sudo pio run --target upload --upload-port /dev/ttyUSB0"

# Also show what we have
echo ""
echo "=== Available Serial Ports ==="
ls -la /dev/ttyS* /dev/ttyUSB* /dev/ttyACM* 2>/dev/null | head -10