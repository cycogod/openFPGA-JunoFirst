#!/usr/bin/env python3
"""
Bit-reverse a Quartus Raw Binary File (.rbf) into Analogue Pocket's .rbf_r format.

Analogue Pocket expects every byte in the Cyclone V bitstream to be LSB/MSB reversed.
"""

import argparse
import pathlib
import sys

# Precomputed 256-entry byte bit-reversal lookup table
REV_TABLE = bytes(int(f"{b:08b}"[::-1], 2) for b in range(256))


def reverse_rbf(src: pathlib.Path, dst: pathlib.Path) -> int:
    if not src.is_file():
        raise FileNotFoundError(f"Input RBF not found: {src}")
    data = src.read_bytes()
    reversed_data = data.translate(REV_TABLE)
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(reversed_data)
    return len(reversed_data)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Convert Quartus .rbf to Analogue Pocket bit-reversed .rbf_r"
    )
    parser.add_argument(
        "input_rbf",
        nargs="?",
        type=pathlib.Path,
        default=pathlib.Path("src/fpga/output_files/ap_core.rbf"),
        help="Input Quartus .rbf path (default: src/fpga/output_files/ap_core.rbf)",
    )
    parser.add_argument(
        "output_rbf_r",
        nargs="?",
        type=pathlib.Path,
        default=pathlib.Path("dist/Cores/openfpga.JunoFirst/bitstream.rbf_r"),
        help="Output Pocket .rbf_r path (default: dist/Cores/openfpga.JunoFirst/bitstream.rbf_r)",
    )
    args = parser.parse_args()

    try:
        nbytes = reverse_rbf(args.input_rbf, args.output_rbf_r)
        print(f"Wrote bit-reversed bitstream: {args.output_rbf_r} ({nbytes:,} bytes)")
        return 0
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
