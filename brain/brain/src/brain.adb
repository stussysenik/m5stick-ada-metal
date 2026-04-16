with Ada.Text_IO;
with Ada.Float_Text_IO;
with GNAT.Sockets;
with Ada.Command_Line;
with Ada.Strings.Unbounded;

procedure Brain is

   use GNAT.Sockets;

   -- Server Configuration
   Port : constant Port_Type := 5555;
   Host : constant String := "127.0.0.1";
   
   -- Define a generic 3D vector for sensor data
   type Vector3 is record
      X, Y, Z : Float;
   end record;

   -- Simulate raw data from the M5Stick's IMU
   Gyroscope_Data     : constant Vector3 := (X => 1.23, Y => -0.45, Z => 2.06);
   Accelerometer_Data : constant Vector3 := (X => 9.81, Y => 0.15,  Z => -0.02);

   -- Socket variables
   Socket : Socket_Type;
   Server : Sock_Addr_Type;
   
   -- Function to convert Vector3 to a String for sending
   function To_String(V : Vector3) return String is
      function F_Str(F : Float) return String is
         S : String := Float'Image(F);
      begin
         return S(S'First + 1 .. S'Last); -- Trim leading space
      end F_Str;
   begin
      return F_Str(V.X) & "," & F_Str(V.Y) & "," & F_Str(V.Z);
   end To_String;

begin
   Ada.Text_IO.Put_Line ("Starting UDP Server on port" & Port_Type'Image(Port));

   -- Create the socket
   Create_Socket (Socket, Family_Inet, Socket_Datagram);
   Set_Socket_Option (Socket, Socket_Level, SO_Broadcast, True);

   -- Set up the server address
   Server.Addr := Addresses (Get_Host_By_Name (Host), 1);
   Server.Port := Port;

   Ada.Text_IO.Put_Line ("Broadcasting sensor data to " & Host & ":" & Port_Type'Image(Port));
   
   -- Main loop to send data
   loop
      declare
         Message : String := "G:" & To_String(Gyroscope_Data) & ";A:" & To_String(Accelerometer_Data);
         Bytes   : Stream_Element_Array (1 .. Message'Length);
         -- Ada 2012 and later has To_Stream attribute
         for I in Message'Range loop
            Bytes(I) := Character'Pos(Message(I));
         end loop;
      begin
         Send_Socket (Socket, Bytes, Server);
         Ada.Text_IO.Put_Line ("Sent: " & Message);
         delay 1.0; -- Delay for 1 second
      end;
   end loop;

exception
   when E : others =>
      Ada.Text_IO.Put_Line ("An error occurred: " & Ada.Exceptions.Exception_Name(E));
      Close_Socket (Socket);

end Brain;
