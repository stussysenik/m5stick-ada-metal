#!/usr/bin/env python3
import serial
import time
import sys

port = '/dev/ttyUSB0'
baud = 115200

print(f"Opening {port} at {baud}...")

try:
    ser = serial.Serial(port, baud, timeout=1, exclusive=False)
    print("Opened!")
    time.sleep(1)
    
    # Try a few reads
    for i in range(5):
        line = ser.readline()
        if line:
            print(f"Got: {line.decode('utf-8', errors='ignore').strip()}")
        else:
            print("No data")
        time.sleep(0.5)
    
    ser.close()
    print("Done")
except Exception as e:
    print(f"Error: {e}")
    sys.exit(1)