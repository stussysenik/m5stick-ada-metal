! Fortran M5Stick Sensor Processing Library
! Signal processing and filtering for IMU data

module m5stick_sensor
    implicit none
    
    ! Sensor data structure
    type :: sensor_data
        real :: acc(3), gyro(3), euler(3)
        real :: pitch, roll, yaw
        integer :: mic_level
        logical :: btn_a, btn_b
    end type sensor_data
    
    ! Kalman filter state for each axis
    type :: kalman_state
        real :: x      ! estimated value
        real :: p      ! estimation error covariance
        real :: q      ! process noise covariance
        real :: r      ! measurement noise covariance
        real :: k      ! Kalman gain
    end type kalman_state

contains

    ! Initialize Kalman filter
    subroutine kalman_init(state, q, r)
        type(kalman_state), intent(out) :: state
        real, intent(in) :: q, r
        state%x = 0.0
        state%p = 1.0
        state%q = q
        state%r = r
        state%k = 0.0
    end subroutine kalman_init

    ! Kalman filter update
    function kalman_update(state, measurement) result(filtered)
        type(kalman_state), intent(inout) :: state
        real, intent(in) :: measurement
        real :: filtered
        
        ! Prediction step
        state%p = state%p + state%q
        
        ! Update step
        state%k = state%p / (state%p + state%r)
        state%x = state%x + state%k * (measurement - state%x)
        state%p = (1.0 - state%k) * state%p
        
        filtered = state%x
    end function kalman_update

    ! Low-pass filter for smoothing
    real function lowpass_filter(prev, current, alpha) result(filtered)
        real, intent(in) :: prev, current
        real, intent(in) :: alpha
        filtered = alpha * current + (1.0 - alpha) * prev
    end function lowpass_filter

    ! Compute magnitude of 3D vector
    real function vector_magnitude(v) result(mag)
        real, intent(in) :: v(3)
        mag = sqrt(v(1)**2 + v(2)**2 + v(3)**2)
    end function vector_magnitude

    ! Normalize vector
    subroutine vector_normalize(v)
        real, intent(inout) :: v(3)
        real :: mag
        mag = vector_magnitude(v)
        if (mag > 0.0) then
            v = v / mag
        end if
    end subroutine vector_normalize

    ! Simple complementary filter for orientation
    ! Combines accelerometer and gyroscope data
    subroutine complementary_filter(acc, gyro, dt, pitch, roll, yaw)
        real, intent(in) :: acc(3), gyro(3)
        real, intent(in) :: dt
        real, intent(inout) :: pitch, roll, yaw
        real :: acc_pitch, acc_roll
        real, parameter :: alpha = 0.98
        
        ! Get angles from accelerometer
        acc_pitch = atan2(acc(2), acc(3)) * 180.0 / 3.14159
        acc_roll = atan2(acc(1), acc(3)) * 180.0 / 3.14159
        
        ! Complementary filter
        pitch = alpha * (pitch + gyro(1) * dt) + (1.0 - alpha) * acc_pitch
        roll = alpha * (roll + gyro(2) * dt) + (1.0 - alpha) * acc_roll
        yaw = yaw + gyro(3) * dt
        
        ! Normalize yaw
        if (yaw > 180.0) yaw = yaw - 360.0
        if (yaw < -180.0) yaw = yaw + 360.0
    end subroutine complementary_filter

    ! Process incoming sensor data
    subroutine process_sensor_data(raw, filtered)
        type(sensor_data), intent(in) :: raw
        type(sensor_data), intent(out) :: filtered
        real :: dt
        dt = 0.05  ! Assuming 20Hz update rate
        
        ! Apply filtering to accelerometer
        filtered%acc(1) = raw%acc(1)
        filtered%acc(2) = raw%acc(2)
        filtered%acc(3) = raw%acc(3)
        
        ! Apply filtering to gyroscope
        filtered%gyro(1) = raw%gyro(1)
        filtered%gyro(2) = raw%gyro(2)
        filtered%gyro(3) = raw%gyro(3)
        
        ! Compute orientation
        call complementary_filter(filtered%acc, filtered%gyro, dt, &
                                  filtered%pitch, filtered%roll, filtered%yaw)
        
        filtered%euler(1) = filtered%pitch
        filtered%euler(2) = filtered%roll
        filtered%euler(3) = filtered%yaw
        filtered%mic_level = raw%mic_level
        filtered%btn_a = raw%btn_a
        filtered%btn_b = raw%btn_b
    end subroutine process_sensor_data

end module m5stick_sensor

! Test program
program test_m5stick
    use m5stick_sensor
    type(sensor_data) :: raw, filtered
    
    ! Initialize with sample data
    raw%acc = [1.0, 0.5, 9.81]
    raw%gyro = [0.1, -0.2, 0.05]
    raw%pitch = 0.0
    raw%roll = 0.0
    raw%yaw = 0.0
    raw%mic_level = 50
    raw%btn_a = .false.
    raw%btn_b = .false.
    
    call process_sensor_data(raw, filtered)
    
    print *, "Filtered pitch:", filtered%pitch
    print *, "Filtered roll:", filtered%roll
    print *, "Filtered yaw:", filtered%yaw
end program test_m5stick