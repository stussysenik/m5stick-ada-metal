#!/bin/bash
# M5Stick-Ada-Metal Build System
# Shell script for building and running

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"

case "$1" in
    build)
        echo "[BUILD] Building Fortran CLI..."
        cd "$PROJECT_ROOT/m5stick"
        gfortran -o m5stick_cli m5stick_cli.f90
        echo "[BUILD] Building Ada Dashboard..."
        cd "$PROJECT_ROOT/ada"
        gnatmake -I. -gnatwa dashboard.adb m5stick.adb serial.adb 2>&1 | grep -v "^x86_64\|warning:"
        echo "[BUILD] Build complete!"
        ;;
    build:ada)
        echo "[BUILD] Building Ada Dashboard..."
        cd "$PROJECT_ROOT/ada"
        gnatmake -I. -gnatwa dashboard.adb m5stick.adb serial.adb 2>&1 | grep -v "^x86_64\|warning:"
        echo "[BUILD] Ada build complete!"
        ;;
    run)
        echo "[RUN] Starting Fortran CLI..."
        "$PROJECT_ROOT/m5stick/m5stick_cli"
        ;;
    run:ada)
        echo "[RUN] Starting Ada Dashboard..."
        "$PROJECT_ROOT/ada/dashboard"
        ;;
    run)
        echo "[RUN] Starting sensor dashboard..."
        "$PROJECT_ROOT/m5stick/m5stick_cli"
        ;;
    check)
        echo "[CHECK] Checking for M5Stick..."
        PORTS=$(ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null | tr '\n' ' ')
        if [ -z "$PORTS" ]; then
            echo "[CHECK] No M5Stick detected - will use simulated data"
        else
            echo "[CHECK] Found: $PORTS"
        fi
        ;;
    clean)
        echo "[CLEAN] Removing build artifacts..."
        rm -f "$PROJECT_ROOT/m5stick/m5stick_cli"
        echo "[CLEAN] Done"
        ;;
    *)
        echo "Usage: $0 {build|run|check|clean}"
        exit 1
        ;;
esac