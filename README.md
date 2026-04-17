# M5Stick-Ada-Metal

Cross-platform sensor dashboard for M5Stick C.

## Stack

| Layer | Language | Purpose |
|-------|----------|---------|
| Firmware | C++ (Arduino) | M5Stick sensor drivers |
| **Compute** | **Ada** | Signal processing, Kalman filter |
| **Logic** | **Ada** | Sensor parsing, complementary filter |
| Scripting | Lua | Sensor data capture |
| Compute | Fortran | Signal processing (alternative) |
| DevOps | Shell | Build system |

## Hardware

**M5Stick C** sensors:
- 6-axis IMU (MPU6886): accelerometer + gyroscope
- Microphone (noise level)
- 2 buttons (A/B)
- 0.96" TFT (80x160)

## Ada Packages

```
ada/
├── m5stick.ads/adb      -- Sensor data types & complementary filter
├── m5stick_kalman.ads/adb -- Kalman filter integration  
├── serial.ads/adb        -- Serial port interface
├── gui_widgets.ads/adb   -- ImGui-style widgets (chart, progress, etc)
└── dashboard.adb        -- Main application
```

## Build & Run

```bash
# Build Fortran CLI
./build.sh build

# Build Ada Dashboard
./build.sh build:ada

# Run Fortran CLI
./build.sh run

# Run Ada Dashboard  
./build.sh run:ada
```

## Serial Protocol

`IMU:ax,ay,az,gx,gy,gz,pitch,roll,yaw,mic,btnA,btnB`

## Current Status

- [x] Ada sensor processing with complementary filter
- [x] Ada Kalman filter integration with brain/kalman
- [x] Ada GUI widgets (Chart, Progress, Color)
- [x] Fortran CLI running with simulated sensor data
- [x] Lua sensor library
- [x] PlatformIO config for M5Stick firmware
- [ ] Real serial port (needs hardware detection)
- [ ] SDL2 GUI rendering (needs headers)