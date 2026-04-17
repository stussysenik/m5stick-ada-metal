-- M5Stick Sensor Package Implementation
with Ada.Text_IO;
with Ada.Numerics.Elementary_Functions;
with Ada.Strings.Fixed;
with Ada.Strings;

package body M5Stick is

   use Ada.Text_IO;
   use Ada.Numerics.Elementary_Functions;

   function Create_Filter (Alpha : Float := 0.98; DT : Float := 0.05) return Filter_State is
   begin
      return (Pitch => 0.0, Roll => 0.0, Yaw => 0.0, Alpha => Alpha, DT => DT);
   end Create_Filter;

   function To_Float_Image (F : Float) return String is
      S : String (1 .. 20);
   begin
      S := Float'Image (F);
      if S (S'First) = ' ' then
         return S (S'First + 1 .. S'Last);
      else
         return S;
      end if;
   end To_Float_Image;

   function To_Integer_Image (I : Integer) return String is
   begin
      return Ada.Strings.Fixed.Trim (Integer'Image (I), Ada.Strings.Both);
   end To_Integer_Image;

   procedure Complementary_Filter
     (Acc    : Vector3;
      Gyro   : Vector3;
      State  : in out Filter_State;
      Result : out Sensor_Data) is

      Acc_Pitch : Float;
      Acc_Roll  : Float;
      PI_Over_180 : constant Float := 3.14159265359 / 180.0;
   begin
      Acc_Pitch := Arctan (Acc.Y, Acc.Z) / PI_Over_180;
      Acc_Roll  := Arctan (Acc.X, Acc.Z) / PI_Over_180;

      State.Pitch := State.Alpha * (State.Pitch + Gyro.X * State.DT) + (1.0 - State.Alpha) * Acc_Pitch;
      State.Roll  := State.Alpha * (State.Roll + Gyro.Y * State.DT) + (1.0 - State.Alpha) * Acc_Roll;
      State.Yaw   := State.Yaw + Gyro.Z * State.DT;

      if State.Yaw > 180.0 then
         State.Yaw := State.Yaw - 360.0;
      elsif State.Yaw < -180.0 then
         State.Yaw := State.Yaw + 360.0;
      end if;

      Result.Acc := Acc;
      Result.Gyro := Gyro;
      Result.Pitch := State.Pitch;
      Result.Roll := State.Roll;
      Result.Yaw := State.Yaw;
   end Complementary_Filter;

   function Parse_IMU_String (Data : String) return Sensor_Data is
      Result : Sensor_Data;
      Colon_Idx : Integer;
      Num_Commas : Integer := 0;
      Values : array (1 .. 12) of Float;
   begin
      Colon_Idx := Ada.Strings.Fixed.Index (Data, ":");

      if Colon_Idx = 0 then
         return Result;
      end if;

      declare
         Values_Str : constant String := Data (Colon_Idx + 1 .. Data'Last);
      begin
         for I in Values_Str'Range loop
            if Values_Str (I) = ',' then
               Num_Commas := Num_Commas + 1;
            end if;
         end loop;

         if Num_Commas >= 11 then
            declare
               Last_Pos : Integer := 0;
               Val_Idx : Integer := 0;
               Start_Pos : Integer := Values_Str'First;
            begin
               for I in Values_Str'Range loop
                  if Values_Str (I) = ',' or I = Values_Str'Last then
                     Val_Idx := Val_Idx + 1;
                     if Val_Idx <= 12 then
                        if I = Values_Str'Last then
                           Last_Pos := I + 1;
                        else
                           Last_Pos := I;
                        end if;
                        declare
                           Token : constant String := Values_Str (Start_Pos .. Last_Pos - 1);
                        begin
                           begin
                              Values (Val_Idx) := Float'Value (Token);
                           exception
                              when others => Values (Val_Idx) := 0.0;
                           end;
                        end;
                        Start_Pos := I + 1;
                     end if;
                  end if;
               end loop;

               Result.Acc.X := Values (1);
               Result.Acc.Y := Values (2);
               Result.Acc.Z := Values (3);
               Result.Gyro.X := Values (4);
               Result.Gyro.Y := Values (5);
               Result.Gyro.Z := Values (6);
               Result.Pitch := Values (7);
               Result.Roll := Values (8);
               Result.Yaw := Values (9);
               Result.Mic_Level := Integer (Values (10));
               Result.Btn_A := (Integer (Values (11)) = 1);
               Result.Btn_B := (Integer (Values (12)) = 1);
            end;
         end if;
      end;

      return Result;
   end Parse_IMU_String;

   function To_String (Data : Sensor_Data) return String is
   begin
      return "Acc:(" & To_Float_Image (Data.Acc.X) & "," & To_Float_Image (Data.Acc.Y) & "," &
             To_Float_Image (Data.Acc.Z) & ") Gyro:(" & To_Float_Image (Data.Gyro.X) & "," &
             To_Float_Image (Data.Gyro.Y) & "," & To_Float_Image (Data.Gyro.Z) & ") P:" &
             To_Float_Image (Data.Pitch) & " R:" & To_Float_Image (Data.Roll) & " Y:" &
             To_Float_Image (Data.Yaw);
   end To_String;

   function Magnitude (V : Vector3) return Float is
   begin
      return Sqrt (V.X * V.X + V.Y * V.Y + V.Z * V.Z);
   end Magnitude;

   function Normalize (V : Vector3) return Vector3 is
      M : constant Float := Magnitude (V);
   begin
      if M > 0.0 then
         return (X => V.X / M, Y => V.Y / M, Z => V.Z / M);
      else
         return (X => 0.0, Y => 0.0, Z => 0.0);
      end if;
   end Normalize;

end M5Stick;