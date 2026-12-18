# CLAUDE.md

## What this is

`umirobot-arduino` is the Arduino companion library (firmware) of the UMIRobot
(IROS 2023, "UMIRobot: An Open-{Software, Hardware} Low-Cost Robotic Manipulator
for Education"). It runs on the Arduino Uno that sits on the UMIRobot PCB and
drives six hobby servos, reads six potentiometers and five digital inputs, and
exchanges joint data with a host PC over serial at 115200 baud. The host-side
software (Python/teleoperation) lives in separate repositories, not here.

## Layout

- `src/UMIRobot.{h,cpp}` - `UMIRobot` class: attach servos/potentiometers/digital
  inputs, `update()` (reads sensors, writes servo targets), serial protocol.
- `src/UMIServo/UMIServo.{h,cpp}` - wrapper around the Arduino `Servo` library,
  joint range -90..90 deg, moves at most 1 deg per `update()` (smooth motion).
- `src/UMIRobotTemplates.h` - `constexpr` helpers (`get_size_of_array`,
  `check_digital_in_port_modes`) used for compile-time checks in the sketch.
- `examples/UMIRobot/UMIRobot.ino` - the sketch to upload (port maps for the PCB).
- `library.properties` - Arduino Library Manager metadata (`architectures=avr`).

## Serial protocol

- Device -> host, every loop (~10 ms):
  `<n_servo> q0 .. q5 <n_pot> p0 .. p5 <n_din> d0 .. d4 UMI\n`
- Host -> device: six integers (target joint angles, degrees) ending in `\n`.

## Build

Arduino IDE / arduino-cli with the `arduino:avr` core and the `Servo` library
(the library uses `#include <Servo.h>` but `library.properties` has no
`depends=Servo`, so install it explicitly):

    arduino-cli core install arduino:avr
    arduino-cli lib install Servo
    arduino-cli compile -b arduino:avr:uno --library . examples/UMIRobot

## Docker

`Dockerfile` (root) + `docker/compile_check.sh`: Debian bookworm-slim,
arduino-cli 1.1.1, `arduino:avr@1.8.6`, `Servo@1.2.2`; runs as non-root user
`umi`. The default command compiles the example sketch for the Uno and prints
flash/RAM usage and `[demo] RESULT: PASS`. This is a compile check only: no
robot hardware is available, so none of the firmware behaviour is executed.

    docker build -t osrr/mmmarinho__umirobot-arduino:demo .
    docker run --rm osrr/mmmarinho__umirobot-arduino:demo
