-- Ada Serial - Reads from FIFO (piped from Python bridge)
with Ada.Text_IO;

package body Serial is

   use Ada.Text_IO;

   FIFO_PATH : constant String := "/tmp/m5stick_fifo";

   function Open (Config : Port_Config) return Port_Handle is
      Handle : Port_Handle;
   begin
      Put_Line ("[Ada] Opening: " & FIFO_PATH);
      Handle := (FD => 0, Is_Open => True);
      return Handle;
   end Open;

   procedure Close (Handle : Port_Handle) is
   begin
      Put_Line ("[Ada] Closing serial");
   end Close;

   function Read_Line (Handle : Port_Handle) return String is
      F : Ada.Text_IO.File_Type;
      Line : String (1 .. 256);
      Last : Natural;
   begin
      if not Handle.Is_Open then
         return "";
      end if;

      begin
         Open (F, In_File, FIFO_PATH);
         Get_Line (F, Line, Last);
         Close (F);
         return Line (1 .. Last);
      exception
         when others =>
            return "";
      end;
   end Read_Line;

   function Write (Handle : Port_Handle; Data : String) return Boolean is
   begin
      Put_Line ("[Ada] Write: " & Data);
      return Handle.Is_Open;
   end Write;

   function Is_Open (Handle : Port_Handle) return Boolean is
   begin
      return Handle.Is_Open;
   end Is_Open;

end Serial;