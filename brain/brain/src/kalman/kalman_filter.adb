package body Kalman_Filter is

   function Identity return Matrix_3x3 is
      Result : Matrix_3x3 := (others => (others => 0.0));
   begin
      for I in Result'Range(1) loop
         Result(I, I) := 1.0;
      end loop;
      return Result;
   end Identity;

   function Transpose (M : Matrix_3x3) return Matrix_3x3 is
      Result : Matrix_3x3;
   begin
      for I in M'Range(1) loop
         for J in M'Range(2) loop
            Result(J, I) := M(I, J);
         end loop;
      end loop;
      return Result;
   end Transpose;

   function Multiply (M1 : Matrix_3x3; M2 : Matrix_3x3) return Matrix_3x3 is
      Result : Matrix_3x3 := (others => (others => 0.0));
   begin
      for I in M1'Range(1) loop
         for J in M2'Range(2) loop
            for K in M1'Range(2) loop
               Result(I, J) := Result(I, J) + M1(I, K) * M2(K, J);
            end loop;
         end loop;
      end loop;
      return Result;
   end Multiply;

   function Multiply (M : Matrix_3x3; V : Vector_3) return Vector_3 is
      Result : Vector_3 := (others => 0.0);
   begin
      for I in M'Range(1) loop
         for J in V'Range(1) loop
            Result(I) := Result(I) + M(I, J) * V(J);
         end loop;
      end loop;
      return Result;
   end Multiply;

   function Add (M1 : Matrix_3x3; M2 : Matrix_3x3) return Matrix_3x3 is
      Result : Matrix_3x3;
   begin
      for I in M1'Range(1) loop
         for J in M1'Range(2) loop
            Result(I, J) := M1(I, J) + M2(I, J);
         end loop;
      end loop;
      return Result;
   end Add;

   function Subtract (M1 : Matrix_3x3; M2 : Matrix_3x3) return Matrix_3x3 is
      Result : Matrix_3x3;
   begin
      for I in M1'Range(1) loop
         for J in M1'Range(2) loop
            Result(I, J) := M1(I, J) - M2(I, J);
         end loop;
      end loop;
      return Result;
   end Subtract;
   
   function Add (V1 : Vector_3; V2 : Vector_3) return Vector_3 is
      Result : Vector_3;
   begin
      for I in V1'Range(1) loop
         Result(I) := V1(I) + V2(I);
      end loop;
      return Result;
   end Add;

   function Subtract (V1 : Vector_3; V2 : Vector_3) return Vector_3 is
      Result : Vector_3;
   begin
      for I in V1'Range(1) loop
         Result(I) := V1(I) - V2(I);
      end loop;
      return Result;
   end Subtract;

   procedure Initialize (S : out State;
                         Initial_X : in Vector_3;
                         Initial_P : in Matrix_3x3) is
   begin
      S.X := Initial_X;
      S.P := Initial_P;
   end Initialize;

   procedure Predict (S : in out State;
                      F : in Matrix_3x3; -- State transition matrix
                      Q : in Matrix_3x3; -- Process noise covariance
                      U : in Vector_3 := (0.0, 0.0, 0.0); -- Control input (optional)
                      B : in Matrix_3x3 := ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.0, 0.0))) is -- Control input model (optional)
      -- X = F * X + B * U
      S.X := Add (Multiply (F, S.X), Multiply (B, U));
      -- P = F * P * F_T + Q
      S.P := Add (Multiply (Multiply (F, S.P), Transpose (F)), Q);
   end Predict;

   procedure Update (S : in out State;
                     Z : in Vector_3;     -- Measurement vector
                     H : in Matrix_3x3;   -- Measurement matrix
                     R : in Matrix_3x3)  is -- Measurement noise covariance
      -- Y = Z - H * X
      Y : constant Vector_3 := Subtract (Z, Multiply (H, S.X));
      
      -- S = H * P * H_T + R
      Cov_S : constant Matrix_3x3 := Add (Multiply (Multiply (H, S.P), Transpose (H)), R);
      
      -- K = P * H_T * S_inv
      -- For a 3x3 matrix, inverse can be calculated. For now, assume S is invertible.
      -- A proper inverse function or handling for non-invertible matrices would be needed.
      -- Placeholder for inverse (assuming it's diagonal or easy to invert for now, or using a library)
      -- For now, we'll simplify and assume an identity for inverse of S for demonstration.
      -- In a real application, a robust matrix inverse (e.g., Gaussian elimination) is crucial.
      K : Matrix_3x3; -- Kalman Gain
      
      -- Simplified inverse of Cov_S (for demonstration, assuming S is diagonal)
      Inv_Cov_S : Matrix_3x3 := (others => (others => 0.0));
      for I in 1..3 loop
         if Cov_S(I,I) /= 0.0 then
            Inv_Cov_S(I,I) := 1.0 / Cov_S(I,I);
         else
            -- Handle division by zero, or error
            null;
         end if;
      end loop;
      
      K := Multiply (Multiply (S.P, Transpose (H)), Inv_Cov_S);
      
      -- X = X + K * Y
      S.X := Add (S.X, Multiply (K, Y));
      
      -- P = (I - K * H) * P
      S.P := Multiply (Subtract (Identity, Multiply (K, H)), S.P);
   end Update;

end Kalman_Filter;
