# Ruby M5Stick Sensor Client
# Cross-platform serial communication with M5Stick

require 'serialport'

class M5StickClient
  attr_reader :acc_x, :acc_y, :acc_z
  attr_reader :gyro_x, :gyro_y, :gyro_z
  attr_reader :pitch, :roll, :yaw
  attr_reader :mic_level, :btn_a, :btn_b

  def initialize(port = nil, baud = 115200)
    @port = port || find_port
    @baud = baud
    @connected = false
    @sp = nil
    
    # Sensor values
    @acc_x = @acc_y = @acc_z = 0.0
    @gyro_x = @gyro_y = @gyro_z = 0.0
    @pitch = @roll = @yaw = 0.0
    @mic_level = 0
    @btn_a = @btn_b = false
  end

  def find_port
    ports = Dir.glob('/dev/ttyUSB*') + Dir.glob('/dev/ttyACM*')
    ports.first || '/dev/ttyUSB0'
  end

  def connect
    return false unless @port
    
    begin
      @sp = SerialPort.new(@port, @baud, 8, 1, SerialPort::NONE)
      @sp.read_timeout = 1000
      @connected = true
      puts "Connected to M5Stick on #{@port}"
      true
    rescue => e
      puts "Connection failed: #{e.message}"
      @connected = false
      false
    end
  end

  def read
    return mock_data unless @connected && @sp
    
    begin
      line = @sp.gets
      return mock_data unless line && line.start_with?('IMU:')
      
      data = line[4..-1].strip.split(',')
      return mock_data if data.length < 12
      
      @acc_x = data[0].to_f
      @acc_y = data[1].to_f
      @acc_z = data[2].to_f
      @gyro_x = data[3].to_f
      @gyro_y = data[4].to_f
      @gyro_z = data[5].to_f
      @pitch = data[6].to_f
      @roll = data[7].to_f
      @yaw = data[8].to_f
      @mic_level = data[9].to_i
      @btn_a = data[10] == '1'
      @btn_b = data[11] == '1'
      
      self
    rescue => e
      puts "Read error: #{e.message}"
      mock_data
    end
  end

  def mock_data
    # Generate simulated sensor data for testing
    t = Time.now.to_f
    @acc_x = Math.sin(t) * 5.0
    @acc_y = Math.cos(t * 1.3) * 5.0
    @acc_z = 9.81
    @gyro_x = Math.sin(t * 2) * 0.5
    @gyro_y = Math.cos(t * 1.7) * 0.5
    @gyro_z = Math.sin(t * 0.8) * 0.5
    @pitch = Math.sin(t * 0.5) * 90
    @roll = Math.cos(t * 0.3) * 45
    @yaw = (t * 30) % 360
    @mic_level = ((Math.sin(t * 10) + 1) * 50).to_i
    @btn_a = false
    @btn_b = false
    self
  end

  def connected?
    @connected
  end

  def close
    @sp.close if @sp
    @connected = false
  end
end

# Test if run directly
if __FILE__ == $0
  client = M5StickClient.new
  puts "Looking for M5Stick on #{client.find_port}..."
  
  if client.connect
    loop do
      client.read
      puts "Acc: #{client.acc_x.round(2)}, #{client.acc_y.round(2)}, #{client.acc_z.round(2)}"
      puts "Gyro: #{client.gyro_x.round(2)}, #{client.gyro_y.round(2)}, #{client.gyro_z.round(2)}"
      sleep 0.5
    end
  else
    puts "Using mock data for testing"
    loop do
      client.read
      puts "P:#{client.pitch.round(1)} R:#{client.roll.round(1)} Y:#{client.yaw.round(1)}"
      sleep 0.1
    end
  end
end