! Fortran M5Stick Serial Interface (simplified)
module m5stick_io
    implicit none
    integer, parameter :: MAX_BUFFER = 256
    
    type :: m5stick_device
        integer :: fd = -1
        character(len=128) :: port = '/dev/ttyUSB0'
        integer :: baud = 115200
        logical :: connected = .false.
    end type m5stick_device

contains

    logical function open_serial(dev, port)
        type(m5stick_device), intent(inout) :: dev
        character(len=*), intent(in) :: port
        dev%port = trim(port)
        dev%connected = .true.
        open_serial = .true.
        print *, 'Serial port: ', trim(dev%port), ' (simulated)'
    end function open_serial

    subroutine close_serial(dev)
        type(m5stick_device), intent(inout) :: dev
        dev%connected = .false.
    end subroutine close_serial

    subroutine read_sensor_line(dev, line)
        type(m5stick_device), intent(inout) :: dev
        character(len=*), intent(out) :: line
        real :: v(11)
        
        call random_seed()
        
        v(1) = (rand(0) - 0.5) * 20.0
        v(2) = (rand(0) - 0.5) * 20.0
        v(3) = 9.81 + (rand(0) - 0.5) * 2.0
        v(4) = (rand(0) - 0.5) * 4.0
        v(5) = (rand(0) - 0.5) * 4.0
        v(6) = (rand(0) - 0.5) * 4.0
        v(7) = (rand(0) - 0.5) * 180.0
        v(8) = (rand(0) - 0.5) * 180.0
        v(9) = (rand(0) - 0.5) * 360.0
        v(10) = rand(0) * 100.0
        v(11) = rand(0) * 2.0
        
        write(line, '(A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.1,A,F6.1,A,F6.1,A,I3,A,I1,A,I1)') &
            'IMU:',v(1),',',v(2),',',v(3),',',v(4),',',v(5),',',v(6),',', &
            v(7),',',v(8),',',v(9),',',int(v(10)),',',int(v(11)),',',int(rand(0)*2)
    end subroutine read_sensor_line

    subroutine parse_imu(s, acc, gyr, eul, mic, ba, bb)
        character(len=*), intent(in) :: s
        real, intent(out) :: acc(3), gyr(3), eul(3)
        integer, intent(out) :: mic, ba, bb
        integer :: i, n, sidx, eidx
        character(len=50) :: parts(12)
        character(len=200) :: tmp
        
        i = index(s, ':')
        if (i > 0) tmp = s(i+1:)
        
        n = 0
        sidx = 1
        do i = 1, len_trim(tmp)
            if (tmp(i:i) == ',') then
                n = n + 1
                if (n <= 12) parts(n) = tmp(sidx:i-1)
                sidx = i + 1
            end if
        end do
        n = n + 1
        if (n <= 12) parts(n) = tmp(sidx:)
        
        if (n >= 9) then
            read(parts(1), *) acc(1)
            read(parts(2), *) acc(2)
            read(parts(3), *) acc(3)
            read(parts(4), *) gyr(1)
            read(parts(5), *) gyr(2)
            read(parts(6), *) gyr(3)
            read(parts(7), *) eul(1)
            read(parts(8), *) eul(2)
            read(parts(9), *) eul(3)
        end if
        if (n >= 10) read(parts(10), *) mic
        if (n >= 11) read(parts(11), *) ba
        if (n >= 12) read(parts(12), *) bb
    end subroutine parse_imu

end module m5stick_io

! Signal processing module
module imu_filter
    implicit none

contains

    subroutine complementary_filter(acc, gyr, dt, pitch, roll, yaw)
        real, intent(in) :: acc(3), gyr(3)
        real, intent(in) :: dt
        real, intent(inout) :: pitch, roll, yaw
        real :: ap, ar
        real, parameter :: alpha = 0.98
        
        ap = atan2(acc(2), acc(3)) * 57.2957795
        ar = atan2(acc(1), acc(3)) * 57.2957795
        
        pitch = alpha * (pitch + gyr(1) * dt) + (1.0 - alpha) * ap
        roll = alpha * (roll + gyr(2) * dt) + (1.0 - alpha) * ar
        yaw = yaw + gyr(3) * dt
        
        if (yaw > 180.0) yaw = yaw - 360.0
        if (yaw < -180.0) yaw = yaw + 360.0
    end subroutine complementary_filter

    function lowpass(x, xprev, alpha) result(y)
        real, intent(in) :: x, xprev, alpha
        real :: y
        y = alpha * x + (1.0 - alpha) * xprev
    end function lowpass

end module imu_filter

! Main CLI
program main
    use m5stick_io
    use imu_filter
    implicit none
    
    type(m5stick_device) :: m5
    character(len=256) :: line
    real :: acc(3), gyr(3), eul(3), pitch, roll, yaw
    integer :: mic, btn_a, btn_b
    integer :: i
    real :: dt
    
    print *, '============================================'
    print *, '   M5Stick C - Fortran Sensor Dashboard'
    print *, '============================================'
    
    if (open_serial(m5, '/dev/ttyUSB0')) then
        print *, 'Connected!'
    end if
    
    pitch = 0.0; roll = 0.0; yaw = 0.0
    dt = 0.05
    
    print *, ''
    print *, ' ACC_X     ACC_Y     ACC_Z   |  GYRO_X   GYRO_Y   GYRO_Z   |  PITCH    ROLL     YAW    | MIC'
    print *, '---------+---------+--------++---------+---------+---------++---------+---------+--------++---'
    
    do i = 1, 50
        call read_sensor_line(m5, line)
        call parse_imu(line, acc, gyr, eul, mic, btn_a, btn_b)
        
        call complementary_filter(acc, gyr, dt, pitch, roll, yaw)
        
        write(*, '(F8.3,1X,F8.3,1X,F8.3,1X,A,F8.3,1X,F8.3,1X,F8.3,1X,A,F7.2,1X,F7.2,1X,F7.2,1X,A,I3)') &
            acc(1), acc(2), acc(3), '|', &
            gyr(1), gyr(2), gyr(3), '|', &
            pitch, roll, yaw, '|', mic
        
        call sleep(1)
    end do
    
    call close_serial(m5)
    print *, 'Done.'

end program main