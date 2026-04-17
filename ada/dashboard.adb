-- Ada M5Stick Dashboard v2.0 with Logging
with M5Stick;
with Serial;
with Ada.Text_IO;
with Ada.Numerics.Float_Random;

procedure Dashboard is

   use Ada.Text_IO;

   Filter : M5Stick.Filter_State;
   Sensor : M5Stick.Sensor_Data;
   Config : Serial.Port_Config;
   Port   : Serial.Port_Handle;

   Gen : Ada.Numerics.Float_Random.Generator;
   Line_Count : Integer := 0;

begin
   Put_Line ("==========================================");
   Put_Line ("   M5Stick Ada Sensor Dashboard v2.0");
   Put_Line ("   Pure Ada - The Truth");
   Put_Line ("==========================================");
   New_Line;

   Put_Line ("[Ada] Initializing filter...");
   Filter := M5Stick.Create_Filter (Alpha => 0.98, DT => 0.05);

   Config.Baud := 115200;
   Config.Bits := 8;
   Config.Parity := 0;
   Config.Stop := 1;

   Put_Line ("[Ada] Opening FIFO connection...");
   Port := Serial.Open (Config);

   if Serial.Is_Open (Port) then
      Put_Line ("[Ada] Connected to M5Stick!");
   else
      Put_Line ("[Ada] Connection ready (listening to FIFO)");
   end if;

   New_Line;
   Put_Line (" ACC_X     ACC_Y     ACC_Z   |  GYRO_X   GYRO_Y   GYRO_Z   |  PITCH    ROLL     YAW    | MIC");
   Put_Line ("---------+---------+--------++---------+---------+---------++---------+---------+--------++---");

   Ada.Numerics.Float_Random.Reset (Gen);

   -- Main loop - runs forever
   loop
      declare
         Line : constant String := Serial.Read_Line (Port);
      begin
         if Line'Length > 4 then
            Line_Count := Line_Count + 1;
            Put_Line ("[Ada] Data #" & Integer'Image (Line_Count) & ": " & Line);
            
            -- Parse IMU string in Ada
            Sensor := M5Stick.Parse_IMU_String (Line);
            
            -- Apply complementary filter in Ada
            M5Stick.Complementary_Filter (Sensor.Acc, Sensor.Gyro, Filter, Sensor);
            
            -- Display filtered data
            Put (Float'Image (Sensor.Acc.X)); Put (' ');
            Put (Float'Image (Sensor.Acc.Y)); Put (' ');
            Put (Float'Image (Sensor.Acc.Z)); Put (" | ");
            Put (Float'Image (Sensor.Gyro.X)); Put (' ');
            Put (Float'Image (Sensor.Gyro.Y)); Put (' ');
            Put (Float'Image (Sensor.Gyro.Z)); Put (" | ");
            Put (Float'Image (Sensor.Pitch)); Put (' ');
            Put (Float'Image (Sensor.Roll)); Put (' ');
            Put (Float'Image (Sensor.Yaw)); Put (" | ");
            Put_Line (Integer'Image (Sensor.Mic_Level));
         else
            Put_Line ("[Ada] Waiting for data... (FIFO empty)");
         end if;
      end;

      delay 0.5;
   end loop;

exception
   when others =>
      Put_Line ("[Ada] Error - closing");
      Serial.Close (Port);
      New_Line;
      Put_Line ("Dashboard closed");

end Dashboard;