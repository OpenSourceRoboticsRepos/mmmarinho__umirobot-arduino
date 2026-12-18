# UMIRobot Arduino library: firmware compile check (no hardware needed).
#
# This repository is the Arduino firmware for the UMIRobot. Without the robot
# (Arduino Uno + UMIRobot PCB + servos) the only thing that can be checked is
# that the library and its example sketch compile for the AVR target with the
# free arduino-cli toolchain. Nothing of the robot's behaviour is executed.
#
# Build:   docker build -t osrr/mmmarinho__umirobot-arduino:demo .
# Run:     docker run --rm osrr/mmmarinho__umirobot-arduino:demo
#          (prints flash/RAM usage and "[demo] RESULT: PASS" if the example compiles)
#
# Other board (any AVR FQBN):
#          docker run --rm -e FQBN=arduino:avr:mega osrr/mmmarinho__umirobot-arduino:demo
#
# Upload to a real board (Linux host, robot connected on /dev/ttyACM0):
#          docker run --rm --device /dev/ttyACM0 osrr/mmmarinho__umirobot-arduino:demo \
#              arduino-cli compile --upload -p /dev/ttyACM0 -b arduino:avr:uno \
#              --library /umirobot /umirobot/examples/UMIRobot

FROM debian:bookworm-slim

ARG ARDUINO_CLI_VERSION=1.1.1
ARG AVR_CORE_VERSION=1.8.6
ARG SERVO_LIB_VERSION=1.2.2

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash umi \
    && curl -fsSL "https://github.com/arduino/arduino-cli/releases/download/v${ARDUINO_CLI_VERSION}/arduino-cli_${ARDUINO_CLI_VERSION}_Linux_64bit.tar.gz" \
       | tar -xz -C /usr/local/bin arduino-cli

USER umi
RUN arduino-cli core update-index \
    && arduino-cli core install "arduino:avr@${AVR_CORE_VERSION}" \
    && arduino-cli lib update-index \
    && arduino-cli lib install "Servo@${SERVO_LIB_VERSION}"
# Servo is #included by src/UMIServo/UMIServo.h but not declared in
# library.properties (no "depends=Servo"), so it is installed explicitly.

COPY --chown=umi:umi . /umirobot

ENV FQBN=arduino:avr:uno
CMD ["/bin/bash", "/umirobot/docker/compile_check.sh"]
