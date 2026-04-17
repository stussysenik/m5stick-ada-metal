-- Ada M5Stick IMU with Kalman Filter Integration
-- Connects M5Stick sensor data to Ada Kalman filter

with Kalman_Filter;
with Ada.Text_IO;

package M5Stick_Kalman is

   type IMU_State is record
      -- Raw sensor data from M5Stick
      Acc_Raw      : Kalman_Filter.Vector_3;
      Gyro_Raw     : Kalman_Filter.Vector_3;
      
      -- Filtered output
      Acc_Filtered : Kalman_Filter.Vector_3;
      Gyro_Filtered: Kalman_Filter.Vector_3;
      
      -- Kalman filter states
      Acc_Kalman   : Kalman_Filter.State;
      Gyro_Kalman  : Kalman_Filter.State;
   end record;

   -- Initialize Kalman filters for IMU
   procedure Initialize_Kalman (State : out IMU_State);

   -- Process raw sensor data through Kalman filter
   procedure Process_IMU
     (Raw_Acc : Kalman_Filter.Vector_3;
      Raw_Gyro : Kalman_Filter.Vector_3;
      State : in out IMU_State;
      Filtered : out IMU_State);

   -- Get orientation from filtered IMU data
   function Get_Orientation (State : IMU_State) return String;

end M5Stick_Kalman;