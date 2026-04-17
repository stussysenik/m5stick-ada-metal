#!/usr/bin/env python3
"""
M5Stick Bridge with logging - reads serial, writes to FIFO with debug logs
"""

import serial
import os
import sys
import time
import threading
import logging
from datetime import datetime

FIFO_PATH = "/tmp/m5stick_fifo"
PORT = "/dev/ttyUSB0"
BAUD = 115200
LOG_FILE = "/tmp/m5stick_bridge.log"

logging.basicConfig(
    level=logging.DEBUG,
    format='%(asctime)s [%(levelname)s] %(message)s',
    handlers=[
        logging.FileHandler(LOG_FILE),
        logging.StreamHandler(sys.stdout)
    ]
)

log = logging.getLogger(__name__)

def reader_thread(ser):
    """Read from M5Stick, write to FIFO"""
    while True:
        try:
            line = ser.readline()
            if line:
                data = line.decode('utf-8', errors='ignore').strip()
                log.debug(f"RAW: {data}")
                
                if data.startswith('IMU:'):
                    try:
                        with open(FIFO_PATH, 'w') as f:
                            f.write(data + '\n')
                            f.flush()
                        log.debug(f"FIFO: {data}")
                    except Exception as e:
                        log.error(f"FIFO write error: {e}")
                else:
                    log.debug(f"Non-IMU: {data}")
        except Exception as e:
            log.error(f"Read error: {e}")
            time.sleep(1)

def main():
    log.info("=" * 50)
    log.info("M5Stick Bridge Starting")
    log.info(f"Port: {PORT}, Baud: {BAUD}")
    log.info(f"FIFO: {FIFO_PATH}")
    log.info("=" * 50)
    
    # Check FIFO
    if os.path.exists(FIFO_PATH):
        log.info("FIFO exists, removing old")
        os.unlink(FIFO_PATH)
    
    os.mkfifo(FIFO_PATH)
    log.info("FIFO created")
    
    # Open serial
    log.info(f"Opening serial port {PORT}...")
    while True:
        try:
            ser = serial.Serial(PORT, BAUD, timeout=1)
            log.info(f"Connected! Serial: {ser}")
            break
        except Exception as e:
            log.error(f"Failed to open {PORT}: {e}")
            time.sleep(2)
    
    log.info("Starting reader thread...")
    reader = threading.Thread(target=reader_thread, args=(ser,), daemon=True)
    reader.start()
    
    log.info("Bridge ready - waiting for data")
    
    # Keep alive
    while True:
        time.sleep(1)

if __name__ == "__main__":
    main()