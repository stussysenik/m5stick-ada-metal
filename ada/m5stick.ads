-- Ada M5Stick Sensor Package
-- Comprehensive IMU and sensor handling in Ada

package M5Stick is
   -- Sensor data types
   type Vector3 is record
      X, Y, Z : Float := 0.0;
   end record;

   type Sensor_Data is record
      Acc      : Vector3;
      Gyro     : Vector3;
      Pitch    : Float := 0.0;
      Roll     : Float := 0.0;
      Yaw      : Float := 0.0;
      Mic_Level : Integer := 0;
      Btn_A    : Boolean := False;
      Btn_B    : Boolean := False;
   end record;

   -- Filter state for complementary filter
   type Filter_State is record
      Pitch   : Float := 0.0;
      Roll    : Float := 0.0;
      Yaw     : Float := 0.0;
      Alpha   : Float := 0.98;
      DT      : Float := 0.05;
   end record;

   -- Initialize filter state
   function Create_Filter (Alpha : Float := 0.98; DT : Float := 0.05) return Filter_State;

   -- Complementary filter for IMU orientation
   procedure Complementary_Filter
     (Acc    : Vector3;
      Gyro   : Vector3;
      State  : in out Filter_State;
      Result : out Sensor_Data);

   -- Parse serial data from M5Stick
   function Parse_IMU_String (Data : String) return Sensor_Data;

   -- Convert sensor data to string for display
   function To_String (Data : Sensor_Data) return String;

   -- Vector operations
   function Magnitude (V : Vector3) return Float;
   function Normalize (V : Vector3) return Vector3;

end M5Stick;