-- Main GUI Application - Sensor Dashboard for M5Stick
-- Ada + SDL2 Immediate Mode GUI

with SDL; use SDL;
with GUI; use GUI;
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Integer_Text_IO;
with Ada.Float_Text_IO;

procedure Dashboard is

   Window : SDL.SDL_Window;
   Renderer : SDL.SDL_Renderer;
   Event : SDL.SDL_Event;
   Running : Boolean := True;

   Ctx : GUI_Context;

   -- Sensor data simulation
   Acc_X, Acc_Y, Acc_Z : Float := 0.0;
   Gyro_X, Gyro_Y, Gyro_Z : Float := 0.0;
   Pitch, Roll, Yaw : Float := 0.0;
   Mic_Level : Integer := 0;

begin
   -- Initialize SDL
   if SDL.Init (SDL.SDL_INIT_VIDEO or SDL.SDL_INIT_TIMER) < 0 then
      Put_Line ("SDL_Init failed");
      return;
   end if;

   Window := SDL.CreateWindow
     (Title => New_String ("M5Stick Sensor Dashboard"),
      X => SDL.SDL_WINDOWPOS_CENTERED,
      Y => SDL.SDL_WINDOWPOS_CENTERED,
      W => 800,
      H => 600,
      Flags => 0);

   Renderer := SDL.CreateRenderer (Window, -1, 0);

   SDL.SetRenderDrawColor (Renderer, 20, 20, 20, 255);
   SDL.RenderClear (Renderer);
   SDL.RenderPresent (Renderer);

   Put_Line ("M5Stick Dashboard Started");
   Put_Line ("Waiting for serial connection...");

   -- Main loop
   while Running loop
      -- Process events
      while SDL.PollEvent (Event'Access) /= 0 loop
         if Event.Type_ = 2 then  -- SDL_QUIT
            Running := False;
         end if;
      end loop;

      -- Simulate sensor data (replace with serial read)
      Acc_X := Acc_X + 0.1;
      if Acc_X > 10.0 then Acc_X := -10.0; end if;
      Acc_Y := Acc_Y + 0.05;
      if Acc_Y > 10.0 then Acc_Y := -10.0; end if;
      Acc_Z := 9.81;
      Gyro_X := Float'Mod (Gyro_X + 0.01) * 2.0 - 1.0;
      Gyro_Y := Float'Mod (Gyro_Y + 0.02) * 2.0 - 1.0;
      Gyro_Z := Float'Mod (Gyro_Z + 0.03) * 2.0 - 1.0;
      Pitch := Pitch + 0.5;
      if Pitch > 180.0 then Pitch := -180.0; end if;
      Roll := Roll + 0.3;
      if Roll > 180.0 then Roll := -180.0; end if;
      Yaw := Yaw + 0.4;
      if Yaw > 360.0 then Yaw := 0.0; end if;
      Mic_Level := (Mic_Level + 1) mod 100;

      -- Render frame
      SDL.SetRenderDrawColor (Renderer, 10, 10, 15, 255);
      SDL.RenderClear (Renderer);

      GUI.Begin_Frame (Ctx);

      -- Title
      GUI.Text (Renderer, "M5Stick Sensor Dashboard", 20, 20, White);

      -- Accelerometer section
      GUI.Text (Renderer, "Accelerometer", 20, 60, Yellow);
      GUI.ProgressBar (Renderer, 20, 85, 200, 20, Acc_X + 10.0, 20.0, Red);
      GUI.ProgressBar (Renderer, 20, 110, 200, 20, Acc_Y + 10.0, 20.0, Green);
      GUI.ProgressBar (Renderer, 20, 135, 200, 20, Acc_Z, 20.0, Blue);

      -- Gyroscope section
      GUI.Text (Renderer, "Gyroscope", 20, 170, Yellow);
      GUI.ProgressBar (Renderer, 20, 195, 200, 20, Gyro_X + 1.0, 2.0, Red);
      GUI.ProgressBar (Renderer, 20, 220, 200, 20, Gyro_Y + 1.0, 2.0, Green);
      GUI.ProgressBar (Renderer, 20, 245, 200, 20, Gyro_Z + 1.0, 2.0, Blue);

      -- Orientation section
      GUI.Text (Renderer, "Orientation (AHRS)", 20, 280, Yellow);
      GUI.ProgressBar (Renderer, 20, 305, 200, 20, Pitch + 180.0, 360.0, Red);
      GUI.ProgressBar (Renderer, 20, 330, 200, 20, Roll + 180.0, 360.0, Green);
      GUI.ProgressBar (Renderer, 20, 355, 200, 20, Yaw, 360.0, Blue);

      -- Microphone
      GUI.Text (Renderer, "Microphone", 20, 390, Yellow);
      GUI.ProgressBar (Renderer, 20, 415, 200, 20, Float(Mic_Level), 100.0, Green);

      -- Connection status
      GUI.Text (Renderer, "Status: Waiting for serial...", 20, 450, Gray);

      -- Quit button
      if GUI.Button (Ctx, "Quit", 650, 530, 100, 40) then
         Running := False;
      end if;

      GUI.End_Frame (Ctx, Renderer);

      SDL.Delay (16);  -- ~60 FPS
   end loop;

   SDL.DestroyRenderer (Renderer);
   SDL.DestroyWindow (Window);
   SDL.Quit;

   Put_Line ("Dashboard closed");

end Dashboard;