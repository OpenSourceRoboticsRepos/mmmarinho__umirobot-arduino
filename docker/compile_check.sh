#!/bin/bash
# Compile the UMIRobot example sketch against the library in this repository.
# Output (build artefacts) goes to a temporary directory or $BUILD_DIR.
set -u
FQBN="${FQBN:-arduino:avr:uno}"
LIB_DIR="${LIB_DIR:-/umirobot}"
BUILD_DIR="${BUILD_DIR:-$(mktemp -d)}"

echo "[demo] arduino-cli $(arduino-cli version | head -n1)"
echo "[demo] compiling ${LIB_DIR}/examples/UMIRobot for ${FQBN}"
if arduino-cli compile --warnings all -b "${FQBN}" \
        --library "${LIB_DIR}" --build-path "${BUILD_DIR}" \
        "${LIB_DIR}/examples/UMIRobot"; then
    ls -l "${BUILD_DIR}"/UMIRobot.ino.hex
    echo "[demo] RESULT: PASS (firmware compiled; no hardware, nothing executed)"
else
    echo "[demo] RESULT: FAIL"
    exit 1
fi
