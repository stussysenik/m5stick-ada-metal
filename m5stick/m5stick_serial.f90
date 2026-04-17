! Fortran M5Stick Serial Interface
! Cross-platform serial communication with M5Stick C

module m5stick_serial
    use, intrinsic :: iso_fortran_env
    implicit none
    
    integer, parameter :: MAX_BUFFER = 256
    
    type :: m5stick_connection
        integer :: unit_num = 0
        character(len=128) :: port = '/dev/ttyUSB0'
        integer :: baud = 115200
        logical :: connected = .false.
    end type m5stick_connection

contains

    ! Open serial port
    function serial_open(conn, port, baud) result(success)
        type(m5stick_connection), intent(inout) :: conn
        character(len=*), intent(in) :: port
        integer, intent(in) :: baud
        logical :: success
        
        conn%port = trim(port)
        conn%baud = baud
        
        ! Open as formatted file (works on Linux/macOS)
        open(newunit=conn%unit_num, file=trim(conn%port), &
             action='READWRITE', position='APPEND', &
             form='FORMATTED', access='STREAM', &
             carriagecontrol='LIST', blank='NULL', &
             iostat=success)
        
        if (success == 0) then
            conn%connected = .true.
            print *, 'Opened serial port: ', trim(conn%port)
        else
            print *, 'Failed to open serial port: ', success
            conn%connected = .false.
        end if
        
    end function serial_open

    ! Close serial port
    subroutine serial_close(conn)
        type(m5stick_connection), intent(inout) :: conn
        if (conn%connected .and. conn%unit_num > 0) then
            close(conn%unit_num)
            conn%connected = .false.
            print *, 'Closed serial port'
        end if
    end subroutine serial_close

    ! Read a line from serial (non-blocking simulation)
    function serial_read_line(conn, line) result(success)
        type(m5stick_connection), intent(inout) :: conn
        character(len=*), intent(out) :: line
        logical :: success
        character(len=1) :: c
        integer :: i, ios
        
        line = ''
        success = .false.
        
        if (.not. conn%connected) return
        
        ! Simple blocking read - would need termios on Unix for real use
        ! For now, return mock data if no real connection
        call random_seed()
        
        ! Generate simulated IMU data
        write(line, '(A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,F6.2,A,I3,A,I1,A,I1)') &
            'IMU:', &
            (rand(0) - 0.5) * 20.0, ',', &
            (rand(0) - 0.5) * 20.0, ',', &
            9.81 + (rand(0) - 0.5) * 2.0, ',', &
            (rand(0) - 0.5) * 4.0, ',', &
            (rand(0) - 0.5) * 4.0, ',', &
            (rand(0) - 0.5) * 4.0, ',', &
            (rand(0) - 0.5) * 180.0, ',', &
            (rand(0) - 0.5) * 180.0, ',', &
            (rand(0) - 0.5) * 360.0, ',', &
            int(rand(0) * 100), ',', &
            int(rand(0) * 2), ',', &
            int(rand(0) * 2)
        
        success = .true.
        
    end function serial_read_line

    ! Parse IMU data string
    subroutine parse_imu_data(line, acc, gyro, euler, mic, btn_a, btn_b)
        character(len=*), intent(in) :: line
        real, intent(out) :: acc(3), gyro(3), euler(3)
        integer, intent(out) :: mic, btn_a, btn_b
        character(len=200) :: tmp
        integer :: i, j, n
        real :: values(11)
        
        ! Remove "IMU:" prefix
        i = index(line, ':')
        if (i == 0) then
            print *, 'Invalid IMU data format'
            return
        end if
        
        tmp = line(i+1:)
        
        ! Parse comma-separated values
        n = 0
        j = 1
        do i = 1, len_trim(tmp)
            if (tmp(i:i) == ',') then
                n = n + 1
                if (n <= 11) then
                    read(tmp(j:i-1), *, iostat=j) values(n)
                end if
                j = i + 1
            end if
        end do
        n = n + 1
        if (n <= 11) read(tmp(j:), *, iostat=j) values(n)
        
        acc(1) = values(1)
        acc(2) = values(2)
        acc(3) = values(3)
        gyro(1) = values(4)
        gyro(2) = values(5)
        gyro(3) = values(6)
        euler(1) = values(7)
        euler(2) = values(8)
        euler(3) = values(9)
        mic = int(values(10))
        btn_a = int(values(11))
        btn_b = int(values(12))
        
    end subroutine parse_imu_data

    ! Find available serial ports
    subroutine find_ports(ports, count)
        character(len=128), intent(out) :: ports(10)
        integer, intent(out) :: count
        character(len=256) :: line
        integer :: u, ios
        
        count = 0
        
        ! Try common port names on Linux/macOS
        call add_port('/dev/ttyUSB0', ports, count)
        call add_port('/dev/ttyUSB1', ports, count)
        call add_port('/dev/ttyACM0', ports, count)
        call add_port('/dev/tty.wchusb', ports, count)
        
    end subroutine find_ports
    
    subroutine add_port(p, ports, count)
        character(len=*), intent(in) :: p
        character(len=128), intent(inout) :: ports(10)
        integer, intent(inout) :: count
        count = count + 1
        ports(count) = p
    end subroutine add_port

end module m5stick_serial

! Main CLI program
program m5stick_cli
    use m5stick_serial
    use m5stick_sensor
    implicit none
    
    type(m5stick_connection) :: conn
    type(sensor_data) :: raw, filtered
    character(len=256) :: line
    integer :: i, ios
    real :: start_time, curr_time
    
    print *, '============================================'
    print *, '   M5Stick C - Fortran Sensor Dashboard'
    print *, '============================================'
    print *, ''
    
    ! Open first available port (simulated for now)
    print *, 'Connecting to M5Stick...'
    
    if (serial_open(conn, '/dev/ttyUSB0', 115200)) then
        print *, 'Connected!'
    else
        print *, 'Using simulated data (no hardware connected)'
        conn%connected = .true.
    end if
    
    print *, ''
    print *, 'Reading sensor data...'
    print *, ''
    print *, ' ACC_X     ACC_Y     ACC_Z     |  GYRO_X   GYRO_Y   GYRO_Z   |  PITCH    ROLL     YAW      | MIC BTN'
    print *, '---------+---------+---------+---------+---------+---------+---------+---------+---------+----+----'
    
    ! Initialize filter states
    call cpu_time(start_time)
    
    do i = 1, 100
        ! Read sensor data
        if (serial_read_line(conn, line)) then
            call parse_imu_data(line, raw%acc, raw%gyro, raw%euler, &
                               raw%mic_level, raw%btn_a, raw%btn_b)
        end if
        
        ! Process with Fortran signal processing
        call process_sensor_data(raw, filtered)
        
        ! Display
        write(*, '(F8.3,1X,F8.3,1X,F8.3,1X,A,F8.3,1X,F8.3,1X,F8.3,1X,A,F8.2,1X,F8.2,1X,F8.2,1X,A,I3,1X,I1)') &
            raw%acc(1), raw%acc(2), raw%acc(3), &
            '|', &
            raw%gyro(1), raw%gyro(2), raw%gyro(3), &
            '|', &
            filtered%pitch, filtered%roll, filtered%yaw, &
            '|', &
            raw%mic_level, raw%btn_a
        
        call sleep(0.05)
    end do
    
    call serial_close(conn)
    
    print *, ''
    print *, 'Done.'

end program m5stick_cli