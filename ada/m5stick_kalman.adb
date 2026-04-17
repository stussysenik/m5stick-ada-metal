-- M5Stick Kalman Filter Integration Implementation
with Ada.Text_IO;
with Ada.Numerics.Elementary_Functions;

package body M5Stick_Kalman is

   use Ada.Text_IO;

   procedure Initialize_Kalman (State : out IMU_State) is
      Initial_X : Kalman_Filter.Vector_3 := (0.0, 0.0, 0.0);
      Initial_P : Kalman_Filter.Matrix_3x3;
      Q : Kalman_Filter.Matrix_3x3;
      R : Kalman_Filter.Matrix_3x3;
   begin
      -- Initialize covariance matrices
      Initial_P := (others => (others => 1.0));
      
      -- Process noise (how much we trust the model)
      Q := (others => (others => 0.01));
      
      -- Measurement noise (how much we trust the sensor)
      R := (others => (others => 0.1));
      
      -- Initialize accelerometer Kalman filter
      Kalman_Filter.Initialize (State.Acc_Kalman, Initial_X, Initial_P);
      
      -- Initialize gyroscope Kalman filter  
      Kalman_Filter.Initialize (State.Gyro_Kalman, Initial_X, Initial_P);
      
      State.Acc_Raw := (0.0, 0.0, 0.0);
      State.Gyro_Raw := (0.0, 0.0, 0.0);
      State.Acc_Filtered := (0.0, 0.0, 0.0);
      State.Gyro_Filtered := (0.0, 0.0, 0.0);
      
      Put_Line ("[Kalman] IMU filters initialized");
   end Initialize_Kalman;

   procedure Process_IMU
     (Raw_Acc : Kalman_Filter.Vector_3;
      Raw_Gyro : Kalman_Filter.Vector_3;
      State : in out IMU_State;
      Filtered : out IMU_State) is

      F : Kalman_Filter.Matrix_3x3;  -- State transition
      Q : Kalman_Filter.Matrix_3x3;   -- Process noise
      H : Kalman_Filter.Matrix_3x3;   -- Measurement matrix
      R : Kalman_Filter.Matrix_3x3;   -- Measurement noise
      Z : Kalman_Filter.Vector_3;     -- Measurement

   begin
      State.Acc_Raw := Raw_Acc;
      State.Gyro_Raw := Raw_Gyro;

      -- Kalman filter for accelerometer
      -- State transition: identity (position doesn't change between measurements)
      F := ((1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0));
      Q := ((0.01, 0.0, 0.0), (0.0, 0.01, 0.0), (0.0, 0.0, 0.01));
      H := ((1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0));
      R := ((0.1, 0.0, 0.0), (0.0, 0.1, 0.0), (0.0, 0.0, 0.1));
      
      Z := Raw_Acc;
      Kalman_Filter.Predict (State.Acc_Kalman, F, Q);
      Kalman_Filter.Update (State.Acc_Kalman, Z, H, R);
      State.Acc_Filtered := State.Acc_Kalman.X;

      -- Kalman filter for gyroscope
      Z := Raw_Gyro;
      Kalman_Filter.Predict (State.Gyro_Kalman, F, Q);
      Kalman_Filter.Update (State.Gyro_Kalman, Z, H, R);
      State.Gyro_Filtered := State.Gyro_Kalman.X;

      Filtered := State;
   end Process_IMU;

   function Get_Orientation (State : IMU_State) return String is
      use Ada.Numerics.Elementary_Functions;
      Pitch, Roll, Yaw : Float;
      PI_Over_180 : constant Float := 180.0 / 3.14159265359;
   begin
      -- Calculate orientation from filtered accelerometer
      Pitch := Arctan (State.Acc_Filtered (2), State.Acc_Filtered (3)) * PI_Over_180;
      Roll  := Arctan (State.Acc_Filtered (1), State.Acc_Filtered (3)) * PI_Over_180;
      
      -- Integrate gyroscope for yaw
      Yaw := State.Gyro_Filtered (3) * 0.05 * PI_Over_180;
      
      return "P:" & Float'Image (Pitch) & " R:" & Float'Image (Roll) & " Y:" & Float'Image (Yaw);
   end Get_Orientation;

end M5Stick_Kalman;