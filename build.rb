#!/usr/bin/env ruby
# M5Stick-Ada-Metal Build System
# Ruby DSL for building and deploying

require 'fileutils'
require 'open3'

class Builder
  attr_reader :project_root
  
  def initialize
    @project_root = File.dirname(File.dirname(__FILE__))
    @platform = RUBY_PLATFORM.include?('linux') ? 'linux' : 'darwin'
  end
  
  def log(msg)
    puts "[BUILD] #{msg}"
  end
  
  def error(msg)
    puts "[ERROR] #{msg}"
    exit 1
  end
  
  # Build Fortran CLI
  def build_fortran
    log "Building Fortran CLI..."
    src_dir = File.join(@project_root, 'm5stick')
    out = File.join(src_dir, 'm5stick_cli')
    
    result = Open3.capture3("gfortran -o #{out} #{File.join(src_dir, 'm5stick_cli.f90')}")
    
    if result[2].success?
      log "Fortran build successful: #{out}"
    else
      error "Fortran build failed: #{result[1]}"
    end
  end
  
  # Check for M5Stick serial connection
  def check_m5stick
    log "Checking for M5Stick..."
    
    ports = Dir.glob('/dev/ttyUSB*') + Dir.glob('/dev/ttyACM*') + Dir.glob('/dev/tty.wch*')
    
    if ports.empty?
      log "No M5Stick detected - will use simulated data"
      nil
    else
      log "Found: #{ports.join(', ')}"
      ports.first
    end
  end
  
  # Run PlatformIO build
  def build_m5stick_firmware
    log "Building M5Stick firmware..."
    
    m5_dir = File.join(@project_root, 'm5stick')
    unless File.exist?(File.join(m5_dir, 'platformio.ini'))
      error "PlatformIO not configured - run: pio project init"
    end
    
    Dir.chdir(m5_dir) do
      system('pio run') || error("PlatformIO build failed")
    end
  end
  
  # Full build
  def build_all
    log "Building all targets..."
    build_fortran
    log "Build complete!"
  end
  
  # Run the CLI
  def run_fortran_cli(port = nil)
    cli = File.join(@project_root, 'm5stick', 'm5stick_cli')
    unless File.executable?(cli)
      log "Building Fortran CLI first..."
      build_fortran
    end
    
    log "Starting sensor dashboard..."
    exec(cli)
  end
  
  # Clean build artifacts
  def clean
    log "Cleaning build artifacts..."
    FileUtils.rm_f(File.join(@project_root, 'm5stick', 'm5stick_cli'))
    log "Clean complete"
  end
end

# CLI interface
if __FILE__ == $0
  builder = Builder.new
  
  case ARGV[0]
  when 'build'
    builder.build_all
  when 'build:firmware'
    builder.build_m5stick_firmware
  when 'run'
    builder.run_fortran_cli(ARGV[1])
  when 'check'
    builder.check_m5stick
  when 'clean'
    builder.clean
  else
    puts "Usage: ruby build.rb [command]"
    puts "Commands:"
    puts "  build          - Build all targets"
    puts "  build:firmware - Build M5Stick firmware"
    puts "  run [port]     - Run sensor dashboard"
    puts "  check          - Check M5Stick connection"
    puts "  clean          - Clean build artifacts"
  end
end