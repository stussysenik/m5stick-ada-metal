-- Pure Ada Linux Serial Port Implementation
-- Using POSIX system calls for real serial I/O

package Serial is
   -- Serial port handle - pure Ada, no C dependencies
   type Port_Handle is private;

   -- Port configuration
   type Port_Config is record
      Port   : String (1 .. 256);
      Baud   : Integer := 115200;
      Bits   : Integer := 8;
      Parity : Integer := 0;
      Stop   : Integer := 1;
   end record;

   -- Open serial port
   function Open (Config : Port_Config) return Port_Handle;

   -- Close port
   procedure Close (Handle : Port_Handle);

   -- Read a line from port
   function Read_Line (Handle : Port_Handle) return String;

   -- Write data to port
   function Write (Handle : Port_Handle; Data : String) return Boolean;

   -- Check if port is open
   function Is_Open (Handle : Port_Handle) return Boolean;

private
   type Port_Handle is record
      FD : Integer := -1;
      Is_Open : Boolean := False;
   end record;

end Serial;