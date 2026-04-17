with Ada.Text_IO;
with GNAT.Sockets;
with Ada.Exceptions;
with Ada.Streams;

procedure Brain is

   use GNAT.Sockets;
   use Ada.Streams;

   -- Server Configuration
   Port : constant Port_Type := 5555;
   Host : constant String := "127.0.0.1";

   -- Define a generic 3D vector for sensor data
   type Vector3 is record
      X, Y, Z : Float;
   end record;

   -- Simulate raw data from the M5Stick's IMU
   Gyroscope_Data     : constant Vector3 := (X => 1.23, Y => -0.45, Z => 2.06);
   Accelerometer_Data : constant Vector3 := (X => 9.81, Y => 0.15, Z => -0.02);

   -- Socket variables
   Socket : Socket_Type;
   Server : Sock_Addr_Type;

   -- Function to convert Vector3 to a String for sending
   function To_String (V : Vector3) return String is
      function F_Str (F : Float) return String is
         S : constant String := Float'Image (F);
      begin
         return S (S'First + 1 .. S'Last); -- Trim leading space
      end F_Str;
   begin
      return F_Str (V.X) & "," & F_Str (V.Y) & "," & F_Str (V.Z);
   end To_String;

begin
   Ada.Text_IO.Put_Line ("Starting UDP Server on port" & Port_Type'Image (Port));

   -- Create the socket
   Create_Socket (Socket, Family_Inet, Socket_Datagram);
   Set_Socket_Option (Socket, Socket_Level, (Broadcast, True));

   -- Set up the server address
   Server.Addr := Addresses (Get_Host_By_Name (Host), 1);
   Server.Port := Port;

   Ada.Text_IO.Put_Line ("Broadcasting to " & Host & ":" & Port_Type'Image (Port));

   -- Main loop to send data
   loop
      declare
         Message : constant String := "G:" & To_String (Gyroscope_Data) &
                                     ";A:" & To_String (Accelerometer_Data);
         Bytes   : Stream_Element_Array (1 .. Stream_Element_Offset (Message'Length));
         Last    : Stream_Element_Offset;
      begin
         for I in Message'Range loop
            Bytes (Stream_Element_Offset (I - Message'First + 1)) :=
               Stream_Element (Character'Pos (Message (I)));
         end loop;

         Send_Socket (Socket, Bytes, Last, Server);
         Ada.Text_IO.Put_Line ("Sent: " & Message);
         delay 1.0; -- Delay for 1 second
      end;
   end loop;

exception
   when E : others =>
      Ada.Text_IO.Put_Line ("Error: " & Ada.Exceptions.Exception_Name (E));
      Close_Socket (Socket);

end Brain;
