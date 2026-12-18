---
venue: IROS
year: 2023
repo: mmmarinho__umirobot-arduino
url: https://github.com/mmmarinho/umirobot-arduino
commit: 1869646
paper: "UMIRobot: An Open-{Software, Hardware} Low-Cost Robotic Manipulator for Education"
languages: C++ (Arduino)
ros: none
upstream_docker: none
replication_files: CLAUDE.md, Dockerfile, .dockerignore, docker/compile_check.sh
base_image: debian:bookworm-slim
gpu_required: "no"
data: none
demo: compile check only; arduino-cli builds examples/UMIRobot for arduino:avr:uno (no hardware, nothing executed)
run_command: docker build -t osrr/mmmarinho__umirobot-arduino:demo . && docker run --rm -e NVIDIA_VISIBLE_DEVICES=void osrr/mmmarinho__umirobot-arduino:demo
result: not_replicable
result_detail: Arduino firmware for the UMIRobot hardware; only a compile check runs (Uno, 7282 B flash 22%, 460 B RAM 22%, 3 -Wreorder warnings); no host-side controller in the repo and no robot, so none of the paper's method runs
fixes: Servo library installed explicitly (included by UMIServo.h but no depends=Servo in library.properties); arduino-cli 1.1.1, arduino:avr 1.8.6, Servo 1.2.2 pinned
image_size: 516 MB
build_minutes: 1
work_minutes: 15
date: "2026-12-18"
---

## Summary

The repository is the Arduino companion library (firmware) of the UMIRobot, a
low-cost 6-DoF educational manipulator (Arduino Uno + custom PCB + hobby
servos + potentiometer-based master). It contains the `UMIRobot` and
`UMIServo` classes and one example sketch to upload to the board. There is no
host-side code (the Python/teleoperation side is in separate repositories) and
no simulator. Without the robot hardware, the only thing that can be checked
is that the firmware compiles with the free arduino-cli toolchain, which it
does after installing the undeclared `Servo` dependency. A compile is plumbing
only; none of the paper's method runs, so the result is `not_replicable`
(same rule as the uvms and LUCIDGames precedents).

## Repository

- HEAD `1869646` (2022-06-29), library version 22.4.0, `architectures=avr`, GPLv3.
- `src/UMIRobot.{h,cpp}`: servo/potentiometer/digital-input handling and a text serial
  protocol (device sends `6 q0..q5 6 p0..p5 5 d0..d4 UMI\n` each loop; host sends six
  integer joint targets ending in `\n`).
- `src/UMIServo/`: `Servo` wrapper, joint limits -90..90 deg, moves 1 deg per update.
- `examples/UMIRobot/UMIRobot.ino`: port map for the UMIRobot PCB, 115200 baud, 10 ms loop.
- CI: only `arduino-lint-action` (no compile).

## Steps

1. Read README, `library.properties`, sources and example. Pure AVR firmware, no
   host program, no tests, no simulation. GPU not needed (and the host GPU is
   down; all runs CPU-only with `-e NVIDIA_VISIBLE_DEVICES=void`, `--cpus=3`; no
   parallel build involved, arduino-cli compiles a few files).
2. Wrote `Dockerfile` (debian:bookworm-slim, arduino-cli 1.1.1 from the GitHub
   release, `arduino:avr@1.8.6` core, non-root user `umi`) and
   `docker/compile_check.sh` (compiles the example with `--warnings all` into a
   `mktemp -d` build dir or `$BUILD_DIR`, prints `[demo] RESULT: PASS|FAIL`).
3. First run failed:
   ```
   /umirobot/src/UMIServo/UMIServo.h:2:10: fatal error: Servo.h: No such file or directory
   ```
   `library.properties` does not declare `depends=Servo`, so a clean toolchain
   lacks it (the IDE usually ships it bundled). Fixed in the Dockerfile with
   `arduino-cli lib install "Servo@1.2.2"`.
4. Second run compiled. Only warnings from the repo: `-Wreorder` in the
   `UMIServo` constructor (member init order). Also noted on reading (not a build
   problem): `~UMIRobot()` uses `delete` instead of `delete[]` on arrays
   allocated with `new[]` (harmless in practice since the object is global and
   never destroyed).
5. Added `CLAUDE.md` and `.dockerignore` (`.git`). Image 516 MB, build about 1 min.

## Result

```
[demo] compiling /umirobot/examples/UMIRobot for arduino:avr:uno
/umirobot/src/UMIServo/UMIServo.h:32:7: warning: 'UMIServo::curr_pos_' will be initialized after [-Wreorder]
Sketch uses 7282 bytes (22%) of program storage space. Maximum is 32256 bytes.
Global variables use 460 bytes (22%) of dynamic memory, leaving 1588 bytes for local variables. Maximum is 2048 bytes.
Used library Version Path
UMIRobot     22.4.0  /umirobot
Servo        1.2.2   /home/umi/Arduino/libraries/Servo
Used platform Version Path
arduino:avr   1.8.6
-rw-r--r-- 1 umi umi 20505 Dec 18 20:47 /tmp/tmp.9KTajPbFML/UMIRobot.ino.hex
[demo] RESULT: PASS (firmware compiled; no hardware, nothing executed)
```

The firmware builds; nothing of the robot's behaviour (servo control,
potentiometer reading, teleoperation) can be executed without the hardware.

## How to reproduce

```
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/mmmarinho__umirobot-arduino.git
cd mmmarinho__umirobot-arduino
docker build -t osrr/mmmarinho__umirobot-arduino:demo .
docker run --rm osrr/mmmarinho__umirobot-arduino:demo
# other AVR board:
docker run --rm -e FQBN=arduino:avr:mega osrr/mmmarinho__umirobot-arduino:demo
# with a real UMIRobot on /dev/ttyACM0 (upload):
docker run --rm --device /dev/ttyACM0 osrr/mmmarinho__umirobot-arduino:demo \
    arduino-cli compile --upload -p /dev/ttyACM0 -b arduino:avr:uno \
    --library /umirobot /umirobot/examples/UMIRobot
```

## Limitations / notes

- `not_replicable`: the repository is hardware firmware only. The compile check is
  a prerequisite, not the paper's method. An AVR simulator (simavr) could run the
  sketch and answer the serial protocol with fake servo/ADC values, but that would
  test only the I/O loop, not the robot, and the host-side controller is not in
  this repository.
- The upload command in the Dockerfile header is untested (no board).
- Possible upstream notes: add `depends=Servo` to `library.properties`; reorder
  member initialisers in `UMIServo` to silence `-Wreorder`; use `delete[]` in
  `~UMIRobot()`.

## Reviewer note (main session, 2026-12-18)
Verified: run.log lines 30-31 show 7282 B flash (22%) and 460 B RAM (22%) on Uno, line 40 `[demo] RESULT: PASS (firmware compiled; no hardware, nothing executed)`. library.properties has no `depends=` line although UMIServo.h includes `<Servo.h>`. `~UMIRobot()` (src/UMIRobot.cpp:56-58) uses scalar `delete` on `new int[]`/`new UMIServo[]` arrays (lines 23-32), and the potentiometer/digital-in arrays are never freed. Classification not_replicable confirmed: only a firmware compile (plumbing) runs, none of the paper's method (uvms/LUCIDGames precedent). No PR.
