#!/usr/bin/env bash
set -euo pipefail

# Build Juno First Analogue Pocket core using local Intel Quartus Prime Lite
# or the community Docker image (raetro/quartus:pocket).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FPGA_DIR="$SCRIPT_DIR/src/fpga"
QUARTUS_IMAGE="${QUARTUS_IMAGE:-raetro/quartus:pocket}"

if command -v quartus_sh >/dev/null 2>&1; then
    echo "Compiling with local Quartus ($(command -v quartus_sh))..."
    (cd "$FPGA_DIR" && quartus_sh --flow compile ap_core)
elif command -v docker >/dev/null 2>&1; then
    echo "Local Quartus not found; compiling via Docker ($QUARTUS_IMAGE)..."
    docker run --rm \
        -v "$SCRIPT_DIR:/build" \
        -w /build/src/fpga \
        "$QUARTUS_IMAGE" \
        quartus_sh --flow compile ap_core
else
    echo "ERROR: Neither 'quartus_sh' nor 'docker' is installed." >&2
    echo "Install Intel Quartus Prime Lite (with Cyclone V device support) or Docker." >&2
    exit 1
fi

echo "Bit-reversing output_files/ap_core.rbf -> dist/Cores/openfpga.JunoFirst/bitstream.rbf_r..."
python3 "$SCRIPT_DIR/tools/reverse_rbf.py" \
    "$FPGA_DIR/output_files/ap_core.rbf" \
    "$SCRIPT_DIR/dist/Cores/openfpga.JunoFirst/bitstream.rbf_r"

echo "Build complete! Copy the contents of dist/ to your Analogue Pocket SD card."
