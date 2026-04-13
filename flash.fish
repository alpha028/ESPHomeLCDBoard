#!/usr/bin/env fish
# Simple helper to validate/compile/flash the ESPHome YAML for this project.
# Usage:
#   ./flash.fish help
#   ./flash.fish config        # validate config
#   ./flash.fish compile       # compile
#   ./flash.fish run [device]  # compile + flash via USB (device optional, e.g. /dev/ttyUSB0)
#   ./flash.fish ota [host]    # compile + upload OTA (host optional)

function show_help
    echo "Usage: flash.fish [command] [options]"
    echo "Commands:" 
    echo "  help            Show this help"
    echo "  config          Validate config (esphome config)"
    echo "  compile         Compile firmware"
    echo "  run [device]    Compile and flash via USB (device optional)"
    echo "  ota [host]      Compile and upload OTA to host IP (host optional)"
    exit 0
end

set -l script_dir (dirname (status -f))
set -l yaml_path "$script_dir/esp32_32e_lcd.yaml"

if test (count $argv) -eq 0
    show_help
end

set cmd $argv[1]

if not type -q esphome
    echo "esphome CLI not found in PATH. Install with: pip install --user esphome" >&2
    exit 1
end

switch $cmd
    case help
        show_help

    case config
        esphome config "$yaml_path"

    case compile
        esphome compile "$yaml_path"

    case run
        set device ""
        if test (count $argv) -ge 2
            set device $argv[2]
        else
            for dev in /dev/ttyUSB* /dev/ttyACM*
                if test -e $dev
                    set device $dev
                    break
                end
            end
        end
        if test -z "$device"
            echo "No serial device found. Specify device: flash.fish run /dev/ttyUSB0" >&2
            exit 1
        end
        esphome run "$yaml_path" --device "$device"

    case ota
        # If user supplies a host (IP/hostname), use it; otherwise let esphome discover
        if test (count $argv) -ge 2
            set host $argv[2]
            esphome run "$yaml_path" --upload-mode ota --device "$host"
        else
            esphome run "$yaml_path" --upload-mode ota
        end

    case '*'
        echo "Unknown command: $cmd" >&2
        show_help
end
