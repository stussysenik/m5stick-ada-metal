-- Ada SDL2 Bindings - Low level wrapper for SDL2
-- For cross-platform graphical computing

package SDL is
   pragma Pure;

   subtype SDL_bool is Integer;
   SDL_FALSE : constant SDL_bool := 0;
   SDL_TRUE : constant SDL_bool := 1;

   subtype Uint8 is Unsigned_8;
   subtype Sint8 is Integer;
   subtype Uint16 is Unsigned_16;
   subtype Sint16 is Integer;
   subtype Uint32 is Unsigned_32;
   subtype Sint32 is Integer;
   subtype Uint64 is Unsigned_64;
   subtype Sint64 is Integer;

   type SDL_Rect is record
      X : Sint32;
      Y : Sint32;
      W : Sint32;
      H : Sint32;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Rect);

   type SDL_Color is record
      R : Uint8;
      G : Uint8;
      B : Uint8;
      A : Uint8;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Color);

   type SDL_Point is record
      X : Sint32;
      Y : Sint32;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Point);

   type SDL_Keycode is new Integer;
   type SDL_Scancode is new Integer;

   type SDL_Window is record
      Data : System.Address;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Window);

   type SDL_Renderer is record
      Data : System.Address;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Renderer);

   type SDL_Texture is record
      Data : System.Address;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Texture);

   type SDL_Surface is record
      Data : System.Address;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Surface);

   type SDL_Event is record
      Type_ : Uint32;
      Timestamp : Uint32;
   end record;
   pragma Convention (C_Pass_By_Copy, SDL_Event);

   SDL_INIT_VIDEO : constant Uint32 := 32;
   SDL_INIT_TIMER : constant Uint32 := 1;

   function Init (flags : Uint32) return Sint32;
   pragma Import (C, Init, "SDL_Init");

   procedure Quit;
   pragma Import (C, Quit, "SDL_Quit");

   function CreateWindow
     (title : Chars_Ptr;
      x, y : Integer;
      w, h : Integer;
      flags : Uint32) return SDL_Window;
   pragma Import (C, CreateWindow, "SDL_CreateWindow");

   procedure DestroyWindow (window : SDL_Window);
   pragma Import (C, DestroyWindow, "SDL_DestroyWindow");

   function CreateRenderer
     (window : SDL_Window;
      index : Integer;
      flags : Uint32) return SDL_Renderer;
   pragma Import (C, CreateRenderer, "SDL_CreateRenderer");

   procedure DestroyRenderer (renderer : SDL_Renderer);
   pragma Import (C, DestroyRenderer, "SDL_DestroyRenderer");

   function SetRenderDrawColor
     (renderer : SDL_Renderer;
      r, g, b, a : Uint8) return Sint32;
   pragma Import (C, SetRenderDrawColor, "SDL_SetRenderDrawColor");

   function RenderClear (renderer : SDL_Renderer) return Sint32;
   pragma Import (C, RenderClear, "SDL_RenderClear");

   procedure RenderPresent (renderer : SDL_Renderer);
   pragma Import (C, RenderPresent, "SDL_RenderPresent");

   function RenderDrawRect
     (renderer : SDL_Renderer;
      rect : access SDL_Rect) return Sint32;
   pragma Import (C, RenderDrawRect, "SDL_RenderDrawRect");

   function RenderFillRect
     (renderer : SDL_Renderer;
      rect : access SDL_Rect) return Sint32;
   pragma Import (C, RenderFillRect, "SDL_RenderFillRect");

   function RenderDrawLine
     (renderer : SDL_Renderer;
      x1, y1, x2, y2 : Sint32) return Sint32;
   pragma Import (C, RenderDrawLine, "SDL_RenderDrawLine");

   function RenderDrawPoint
     (renderer : SDL_Renderer;
      x, y : Sint32) return Sint32;
   pragma Import (C, RenderDrawPoint, "SDL_RenderDrawPoint");

   function PollEvent (event : access SDL_Event) return Sint32;
   pragma Import (C, PollEvent, "SDL_PollEvent");

   function GetTicks return Uint32;
   pragma Import (C, GetTicks, "SDL_GetTicks");

   procedure Delay (ms : Uint32);
   pragma Import (C, Delay, "SDL_Delay");

   SDL_WINDOWPOS_CENTERED : constant Integer := 16#2FFF0000#;

end SDL;