-- Ada GUI Widget Library - Dear ImGui-style Immediate Mode GUI
-- Pure Ada implementation for cross-platform rendering

package GUI.Widgets is
   pragma Pure;

   type Color is record
      R, G, B, A : Float range 0.0 .. 1.0;
   end record;

   -- Predefined colors
   Black : constant Color := (0.0, 0.0, 0.0, 1.0);
   White : constant Color := (1.0, 1.0, 1.0, 1.0);
   Red   : constant Color := (1.0, 0.0, 0.0, 1.0);
   Green : constant Color := (0.0, 1.0, 0.0, 1.0);
   Blue  : constant Color := (0.0, 0.0, 1.0, 1.0);
   Yellow : constant Color := (1.0, 1.0, 0.0, 1.0);
   Gray  : constant Color := (0.5, 0.5, 0.5, 1.0);
   Dark  : constant Color := (0.1, 0.1, 0.1, 1.0);

   -- Rectangle for positioning
   type Rectangle is record
      X, Y : Float;
      W, H : Float;
   end record;

   -- Button state
   type Button_State is (Idle, Hover, Pressed);

   -- Progress bar data
   type Progress is record
      Value : Float;
      Max   : Float;
   end record;

   -- Chart data for plotting
   type Chart_Buffer is array (1 .. 100) of Float;
   type Chart is record
      Data      : Chart_Buffer;
      Index     : Integer range 1 .. 100;
      Min_Value : Float;
      Max_Value : Float;
   end record;

   -- Initialize a chart
   function Create_Chart (Min, Max : Float) return Chart;

   -- Add value to chart
   procedure Add_Chart_Value (C : in out Chart; Value : Float);

end GUI.Widgets;