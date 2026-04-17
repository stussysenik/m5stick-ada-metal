#include <M5StickC.h>

float accX = 0.0F, accY = 0.0F, accZ = 0.0F;
float gyroX = 0.0F, gyroY = 0.0F, gyroZ = 0.0F;
float pitch = 0.0F, roll = 0.0F, yaw = 0.0F;
bool btnA_pressed = false;
bool btnB_pressed = false;

const unsigned long UPDATE_INTERVAL = 50;

void setup() {
  M5.begin();
  M5.Lcd.setRotation(1);
  M5.Lcd.fillScreen(BLACK);
  M5.Lcd.setTextSize(2);
  M5.Lcd.println("M5Stick Ada-Metal");
  M5.Lcd.println("Sensors: Ready");
  
  if (M5.IMU.Init() != 0) {
    M5.Lcd.println("IMU init failed");
  } else {
    M5.Lcd.println("IMU OK");
  }
  
  delay(1000);
  M5.Lcd.fillScreen(BLACK);
}

void updateSensors() {
  M5.IMU.getGyroData(&gyroX, &gyroY, &gyroZ);
  M5.IMU.getAccelData(&accX, &accY, &accZ);
  M5.IMU.getAhrsData(&pitch, &roll, &yaw);
  
  btnA_pressed = M5.BtnA.isPressed();
  btnB_pressed = M5.BtnB.isPressed();
}

void displaySensors() {
  M5.Lcd.setCursor(0, 0);
  M5.Lcd.printf("Acc: %+.2f %+.2f %+.2f\n", accX, accY, accZ);
  M5.Lcd.printf("Gyr: %+.2f %+.2f %+.2f\n", gyroX, gyroY, gyroZ);
  M5.Lcd.printf("Ori: P:%+.1f R:%+.1f Y:%+.1f\n", pitch, roll, yaw);
  M5.Lcd.printf("BTN A:%d B:%d", btnA_pressed, btnB_pressed);
}

void sendSerialData() {
  Serial.print("IMU:");
  Serial.print(accX, 2); Serial.print(",");
  Serial.print(accY, 2); Serial.print(",");
  Serial.print(accZ, 2); Serial.print(",");
  Serial.print(gyroX, 2); Serial.print(",");
  Serial.print(gyroY, 2); Serial.print(",");
  Serial.print(gyroZ, 2); Serial.print(",");
  Serial.print(pitch, 2); Serial.print(",");
  Serial.print(roll, 2); Serial.print(",");
  Serial.print(yaw, 2); Serial.print(",");
  Serial.print(0); Serial.print(",");
  Serial.print(btnA_pressed ? 1 : 0); Serial.print(",");
  Serial.println(btnB_pressed ? 1 : 0);
}

void loop() {
  M5.update();
  updateSensors();
  displaySensors();
  sendSerialData();
  delay(UPDATE_INTERVAL);
}