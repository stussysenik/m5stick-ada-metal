-- M5Stick Sensor Library for Lua
-- Cross-platform IMU data capture and processing

local M5Stick = {}
M5Stick.__index = M5Stick

function M5Stick.new(port, baud)
    local self = setmetatable({}, M5Stick)
    self.port = port or "/dev/ttyUSB0"
    self.baud = baud or 115200
    self.connected = false
    
    -- Sensor state
    self.acc = {x=0, y=0, z=0}
    self.gyro = {x=0, y=0, z=0}
    self.pitch = 0
    self.roll = 0
    self.yaw = 0
    self.mic = 0
    self.btn_a = false
    self.btn_b = false
    
    -- Filter state for complementary filter
    self.alpha = 0.98
    self.dt = 0.05
    
    return self
end

function M5Stick:connect(port)
    if port then self.port = port end
    
    -- In a real implementation, this would open a serial port
    -- For now, use simulated data
    self.connected = true
    
    print(string.format("[M5Stick] Connected to %s at %d baud", self.port, self.baud))
    return true
end

function M5Stick:disconnect()
    self.connected = false
    print("[M5Stick] Disconnected")
end

function M5Stick:read()
    if not self.connected then
        return nil
    end
    
    -- Simulate sensor reading
    local t = os.clock()
    
    self.acc.x = math.sin(t) * 10 + math.random() * 2
    self.acc.y = math.cos(t * 1.3) * 10 + math.random() * 2
    self.acc.z = 9.81 + math.random() * 2
    
    self.gyro.x = math.sin(t * 2) * 2 + math.random() * 0.5
    self.gyro.y = math.cos(t * 1.7) * 2 + math.random() * 0.5
    self.gyro.z = math.sin(t * 0.8) * 2 + math.random() * 0.5
    
    -- Complementary filter for orientation
    local acc_pitch = math.atan2(self.acc.y, self.acc.z) * 57.29578
    local acc_roll = math.atan2(self.acc.x, self.acc.z) * 57.29578
    
    self.pitch = self.alpha * (self.pitch + self.gyro.x * self.dt) + (1 - self.alpha) * acc_pitch
    self.roll = self.alpha * (self.roll + self.gyro.y * self.dt) + (1 - self.alpha) * acc_roll
    self.yaw = self.yaw + self.gyro.z * self.dt
    
    -- Normalize yaw
    if self.yaw > 180 then self.yaw = self.yaw - 360
    elseif self.yaw < -180 then self.yaw = self.yaw + 360 end
    
    self.mic = math.floor(math.random() * 100)
    self.btn_a = false
    self.btn_b = false
    
    return self
end

function M5Stick:get_acceleration()
    return self.acc.x, self.acc.y, self.acc.z
end

function M5Stick:get_gyroscope()
    return self.gyro.x, self.gyro.y, self.gyro.z
end

function M5Stick:get_orientation()
    return self.pitch, self.roll, self.yaw
end

function M5Stick:get_all()
    return {
        acc = self.acc,
        gyro = self.gyro,
        orientation = {pitch = self.pitch, roll = self.roll, yaw = self.yaw},
        mic = self.mic,
        buttons = {a = self.btn_a, b = self.btn_b}
    }
end

-- Vector math helpers
function M5Stick.vector_magnitude(x, y, z)
    return math.sqrt(x*x + y*y + z*z)
end

function M5Stick.normalize(x, y, z)
    local mag = M5Stick.vector_magnitude(x, y, z)
    if mag > 0 then
        return x/mag, y/mag, z/mag
    end
    return 0, 0, 0
end

-- Export for use as module
return M5Stick