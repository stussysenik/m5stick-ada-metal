# M5Stick-Ada-Metal Architecture

## Data Flow

```
M5Stick C (Hardware)
       │
       ▼ USB serial
  /dev/ttyUSB0 ──────────────┐
                             │
                             ▼
                 [Linux Kernel Driver]
                             │
       ┌─────────────────────┴─────────────────────┐
       │                                           │
       ▼                                           ▼
Python Bridge (bridge.py)              Ada Dashboard (ada/dashboard)
- Reads /dev/ttyUSB0                   - Reads from FIFO
- Writes to FIFO                       - Parses IMU string
- Just a byte pipe                     - Runs complementary filter
                                       - Runs Kalman filter
                                       - Displays sensor data
```

## Files

| Component | File | Purpose |
|-----------|------|---------|
| M5Stick Firmware | `m5stick/src/main.cpp` | Arduino - reads IMU, outputs `IMU:ax,ay,az,gx,gy,gz,p,r,y,btnA,btnB` |
| Python Bridge | `bridge.py` | Minimal - reads USB, writes to `/tmp/m5stick_fifo` |
| Ada Serial | `ada/serial.ads/adb` | Reads FIFO, parses string |
| Ada M5Stick | `ada/m5stick.ads/adb` | Complementary filter, sensor types |
| Ada Kalman | `ada/m5stick_kalman.ads/adb` | Integrates with brain/kalman |
| Ada Dashboard | `ada/dashboard.adb` | Main app - displays all sensor data |

## Run It

```bash
# 1. Start Python bridge (needs dialout group - log out/in once)
python3 /home/senik/Desktop/m5stick-ada-metal/bridge.py

# 2. In another terminal, run Ada dashboard
/home/senik/Desktop/m5stick-ada-metal/ada/dashboard
```

## Ada Processing Pipeline

```
Raw IMU string ──► Parse_IMU_String ──► Sensor_Data
                                            │
                    ┌────────────────────────┴────────────────────────┐
                    ▼                                                 ▼
        Complementary_Filter                    Kalman_Filter
        (Ada m5stick.adb)                      (Ada m5stick_kalman.adb)
                    │                                                 │
                    └────────────────────────┬────────────────────────┘
                                             ▼
                                      Display / Output
```

The **truth** is in Ada - signal processing, filtering, display all Ada.