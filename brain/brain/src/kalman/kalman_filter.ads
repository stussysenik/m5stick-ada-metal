package Kalman_Filter is

   -- Define a 3D vector for state and measurement
   type Vector_3 is array (1 .. 3) of Float;

   -- Define 3x3 matrix for covariance, state transition, etc.
   type Matrix_3x3 is array (1 .. 3, 1 .. 3) of Float;

   -- Represents the state of the Kalman Filter
   type State is record
      X       : Vector_3;     -- State vector (e.g., position, velocity, acceleration)
      P       : Matrix_3x3;   -- Covariance matrix
   end record;

   -- Initialize the Kalman Filter state
   procedure Initialize (S : out State;
                         Initial_X : in Vector_3;
                         Initial_P : in Matrix_3x3);

   -- Predict the next state
   procedure Predict (S : in out State;
                      F : in Matrix_3x3; -- State transition matrix
                      Q : in Matrix_3x3; -- Process noise covariance
                      U : in Vector_3 := (0.0, 0.0, 0.0); -- Control input (optional)
                      B : in Matrix_3x3 := ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (0.0, 0.0, 0.0))); -- Control input model (optional)

   -- Update the state with a new measurement
   procedure Update (S : in out State;
                     Z : in Vector_3;     -- Measurement vector
                     H : in Matrix_3x3;   -- Measurement matrix
                     R : in Matrix_3x3);  -- Measurement noise covariance

   -- Helper for Matrix Transpose
   function Transpose (M : Matrix_3x3) return Matrix_3x3;

   -- Helper for Matrix Multiplication
   function Multiply (M1 : Matrix_3x3; M2 : Matrix_3x3) return Matrix_3x3;
   function Multiply (M  : Matrix_3x3; V  : Vector_3)   return Vector_3;
   
   -- Helper for Matrix Addition/Subtraction
   function Add (M1 : Matrix_3x3; M2 : Matrix_3x3) return Matrix_3x3;
   function Subtract (M1 : Matrix_3x3; M2 : Matrix_3x3) return Matrix_3x3;
   function Add (V1 : Vector_3; V2 : Vector_3) return Vector_3;
   function Subtract (V1 : Vector_3; V2 : Vector_3) return Vector_3;

private
   -- Internal helper for identity matrix
   function Identity return Matrix_3x3;

end Kalman_Filter;
