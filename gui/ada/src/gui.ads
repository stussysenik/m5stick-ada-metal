-- GUI Framework in Ada - Minimal Immediate Mode GUI (like Dear ImGui)
-- Cross-platform rendering and interaction

with SDL; use SDL;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

package GUI is

   type Color is record
      R, G, B, A : Uint8;
   end record;

   White : constant Color := (255, 255, 255, 255);
   Black : constant Color := (0, 0, 0, 255);
   Red : constant Color := (255, 50, 50, 255);
   Green : constant Color := (50, 255, 50, 255);
   Blue : constant Color := (50, 50, 255, 255);
   Yellow : constant Color := (255, 255, 50, 255);
   Gray : constant Color := (128, 128, 128, 255);
   DarkGray : constant Color := (64, 64, 64, 255);

   type Widget is record
      X, Y, W, H : Integer;
   end record;

   type Button_State is (Idle, Hover, Pressed);

   type GUI_Context is record
      Mouse_X, Mouse_Y : Integer;
      Mouse_Down : Boolean;
      Focused : Boolean;
   end record;

   procedure Begin_Frame (Ctx : in out GUI_Context);
   procedure End_Frame (Ctx : in out GUI_Context; Renderer : SDL_Renderer);

   function Button
     (Ctx : in out GUI_Context;
      Label : String;
      X, Y, W, H : Integer) return Boolean;

   procedure Text
     (Renderer : SDL_Renderer;
      Text : String;
      X, Y : Integer;
      C : Color := White);

   procedure Rectangle
     (Renderer : SDL_Renderer;
      X, Y, W, H : Integer;
      C : Color;
      Filled : Boolean := False);

   procedure ProgressBar
     (Renderer : SDL_Renderer;
      X, Y, W, H : Integer;
      Value, Max : Float;
      C : Color);

   procedure Graph
     (Renderer : SDL_Renderer;
      X, Y, W, H : Integer;
      Data : access Float;
      Data_Length : Integer;
      C : Color);

end GUI;