# M5Stick Ada-Metal

Cross-platform sensor data processing stack with Ada brain, Swift eye, Kalman filter, and M5StickC firmware.

## Architecture

- **M5StickC Firmware** (`m5stick/src/main.cpp`): Reads IMU (accelerometer, gyroscope) and AHRS orientation data, outputs via serial
- **Ada Brain** (`brain/brain/`): Kalman filter implementation in Ada for sensor fusion
- **Ada Bridge/Client** (`ada/`, `m5stick/ada_client.py`): Serial communication and processing in Ada with Python bridge
- **Swift Eye** (`eye/`): GodStackEye - SwiftUI cross-platform visualization app
- **GUI** (`gui/ada/`): SDL-based Ada GUI dashboard

## Building

### M5StickC Firmware
```bash
cd m5stick
pio run
```

### Ada Components
```bash
cd ada
gnatmake -P ada_dashboard.gpr
```

### Ada Brain (Kalman Filter)
```bash
cd brain/brain
alr build
```

### Swift Eye (macOS/iOS)
```bash
cd eye
xcodebuild -scheme GodStackEye
```

## Data Flow

```
M5StickC (IMU) → Serial → Ada (Kalman filter) → Python Bridge → SwiftUI GUI
```

## License

See LICENSE.txt