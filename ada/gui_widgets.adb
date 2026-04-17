-- GUI Widgets Implementation
package body GUI.Widgets is

   function Create_Chart (Min, Max : Float) return Chart is
   begin
      return (Data => (others => 0.0), Index => 1, Min_Value => Min, Max_Value => Max);
   end Create_Chart;

   procedure Add_Chart_Value (C : in out Chart; Value : Float) is
   begin
      C.Data (C.Index) := Value;
      C.Index := C.Index + 1;
      if C.Index > 100 then
         C.Index := 1;
      end if;
   end Add_Chart_Value;

end GUI.Widgets;