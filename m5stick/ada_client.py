import serial
import struct
import time
from dataclasses import dataclass

@dataclass
class SensorData:
    acc_x: float = 0.0
    acc_y: float = 0.0
    acc_z: float = 0.0
    gyro_x: float = 0.0
    gyro_y: float = 0.0
    gyro_z: float = 0.0
    pitch: float = 0.0
    roll: float = 0.0
    yaw: float = 0.0
    mic_level: int = 0
    btn_a: bool = False
    btn_b: bool = False

class M5StickClient:
    def __init__(self, port: str = None, baud: int = 115200):
        self.port = port
        self.baud = baud
        self.serial = None
        self.connected = False
        
    def connect(self, port: str = None) -> bool:
        if port:
            self.port = port
        if not self.port:
            return False
        try:
            self.serial = serial.Serial(self.port, self.baud, timeout=1)
            time.sleep(2)
            self.connected = True
            return True
        except Exception as e:
            print(f"Connection failed: {e}")
            self.connected = False
            return False
            
    def read_sensor_data(self) -> SensorData:
        if not self.connected or not self.serial:
            return SensorData()
        
        try:
            line = self.serial.readline().decode('utf-8').strip()
            if line.startswith("IMU:"):
                parts = line[4:].split(',')
                if len(parts) >= 11:
                    return SensorData(
                        acc_x=float(parts[0]),
                        acc_y=float(parts[1]),
                        acc_z=float(parts[2]),
                        gyro_x=float(parts[3]),
                        gyro_y=float(parts[4]),
                        gyro_z=float(parts[5]),
                        pitch=float(parts[6]),
                        roll=float(parts[7]),
                        yaw=float(parts[8]),
                        mic_level=int(parts[9]),
                        btn_a=parts[10] == '1',
                        btn_b=parts[11] == '1'
                    )
        except Exception:
            pass
        return SensorData()
    
    def close(self):
        if self.serial:
            self.serial.close()
            self.connected = False

def find_m5stick_port() -> str:
    import glob
    patterns = ['/dev/ttyUSB*', '/dev/ttyACM*', '/dev/tty.wch*']
    for pattern in patterns:
        for dev in glob.glob(pattern):
            return dev
    return None