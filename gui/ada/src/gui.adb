with SDL; use SDL;
with Ada.Text_IO; use Ada.Text_IO;

package body GUI is

   procedure Begin_Frame (Ctx : in out GUI_Context) is
   begin
      Ctx.Focused := True;
   end Begin_Frame;

   procedure End_Frame (Ctx : in out GUI_Context; Renderer : SDL_Renderer) is
   begin
      SDL.RenderPresent (Renderer);
   end End_Frame;

   function Button
     (Ctx : in out GUI_Context;
      Label : String;
      X, Y, W, H : Integer) return Boolean is
      Hovered : Boolean := False;
      Pressed : Boolean := False;
   begin
      if Ctx.Mouse_X in X .. X + W and Ctx.Mouse_Y in Y .. Y + H then
         Hovered := True;
         if Ctx.Mouse_Down then
            Pressed := True;
         end if;
      end if;

      if Hovered then
         Rectangle (Renderer, X, Y, W, H, Gray, True);
      else
         Rectangle (Renderer, X, Y, W, H, DarkGray, True);
      end if;

      if Pressed then
         Rectangle (Renderer, X + 2, Y + 2, W - 4, H - 4, Red, True);
      end if;

      return Pressed;
   end Button;

   procedure Text
     (Renderer : SDL_Renderer;
      Text : String;
      X, Y : Integer;
      C : Color) is
   begin
      Put_Line ("[GUI] Text: " & Text & " at (" & X'Image & "," & Y'Image & ")");
   end Text;

   procedure Rectangle
     (Renderer : SDL_Renderer;
      X, Y, W, H : Integer;
      C : Color;
      Filled : Boolean := False) is
      R : SDL_Rect;
      Res : Sint32;
   begin
      R.X := Sint32 (X);
      R.Y := Sint32 (Y);
      R.W := Sint32 (W);
      R.H := Sint32 (H);

      SDL.SetRenderDrawColor (Renderer, C.R, C.G, C.B, C.A);

      if Filled then
         Res := SDL.RenderFillRect (Renderer, R'Access);
      else
         Res := SDL.RenderDrawRect (Renderer, R'Access);
      end if;
   end Rectangle;

   procedure ProgressBar
     (Renderer : SDL_Renderer;
      X, Y, W, H : Integer;
      Value, Max : Float;
      C : Color) is
   begin
      Rectangle (Renderer, X, Y, W, H, Gray, True);
      if Max > 0.0 and Value > 0.0 then
         declare
            Bar_W : Integer := Integer (Float (W) * (Value / Max));
         begin
            if Bar_W > 0 then
               Rectangle (Renderer, X, Y, Bar_W, H, C, True);
            end if;
         end;
      end if;
   end ProgressBar;

   procedure Graph
     (Renderer : SDL_Renderer;
      X, Y, W, H : Integer;
      Data : access Float;
      Data_Length : Integer;
      C : Color) is
   begin
      Rectangle (Renderer, X, Y, W, H, Black, True);
      Rectangle (Renderer, X, Y, W, H, White, False);
   end Graph;

end GUI;