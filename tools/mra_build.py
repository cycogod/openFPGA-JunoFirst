#!/usr/bin/env python3
"""
Build the packed Analogue Pocket ROM (junofrst.rom, 106,496 bytes = 0x1A000)
from user-supplied MAME Juno First ROM archive(s).

Memory layout expected by src/fpga/core/core_top.sv:
  0x00000 - 0x05FFF (24 KB): Main CPU program ROMs (3 x 8 KB) -> ioctl_index 0
  0x06000 - 0x11FFF (48 KB): Banked code/gfx ROMs  (6 x 8 KB) -> ioctl_index 0
  0x12000 - 0x17FFF (24 KB): Blitter sprite ROMs   (3 x 8 KB) -> ioctl_index 0
  0x18000 - 0x18FFF ( 4 KB): Z80 sound CPU ROM     (1 x 4 KB) -> ioctl_index 1
  0x19000 - 0x19FFF ( 4 KB): i8039 sound MCU ROM   (1 x 4 KB) -> ioctl_index 2
  Total: 106,496 bytes (0x1A000)
"""

import argparse
import pathlib
import sys
import zipfile
import zlib
from typing import Dict, List, Tuple

EXPECTED_TOTAL_SIZE = 0x1A000  # 106,496 bytes

# Each tuple: (filename, expected_size, expected_crc32)
ROM_SETS: Dict[str, List[Tuple[str, int, int]]] = {
    "junofrst": [
        # Program ROMs (0x00000 - 0x05FFF)
        ("jfa_b9.bin",  0x2000, 0xF5A7AB9D),
        ("jfb_b10.bin", 0x2000, 0xF20626E0),
        ("jfc_a10.bin", 0x2000, 0x1E7744A7),
        # Banked ROMs (0x06000 - 0x11FFF)
        ("jfc1_a4.bin", 0x2000, 0x03CCBF1D),
        ("jfc2_a5.bin", 0x2000, 0xCB372372),
        ("jfc3_a6.bin", 0x2000, 0x879D194B),
        ("jfc4_a7.bin", 0x2000, 0xF28AF80B),
        ("jfc5_a8.bin", 0x2000, 0x0539F328),
        ("jfc6_a9.bin", 0x2000, 0x1DA2AD6E),
        # Blitter ROMs (0x12000 - 0x17FFF)
        ("jfs3_c7.bin", 0x2000, 0xAEACF6DB),
        ("jfs4_d7.bin", 0x2000, 0x206D954C),
        ("jfs5_e7.bin", 0x2000, 0x1EB87A6E),
        # Z80 Sound ROM (0x18000 - 0x18FFF)
        ("jfs1_j3.bin", 0x1000, 0x235A2893),
        # i8039 MCU ROM (0x19000 - 0x19FFF)
        ("jfs2_p4.bin", 0x1000, 0xD0FA5D5F),
    ],
    "junofrstg": [
        # Gottlieb license revision (uses parent junofrst.zip for shared ROMs)
        ("jfg_a.9b",    0x2000, 0x8F77D1C5),
        ("jfg_b.10b",   0x2000, 0xCD645673),
        ("jfg_c.10a",   0x2000, 0x47852761),
        ("jfgc1.4a",    0x2000, 0x90A05AE6),
        ("jfc2_a5.bin", 0x2000, 0xCB372372),
        ("jfc3_a6.bin", 0x2000, 0x879D194B),
        ("jfgc4.7a",    0x2000, 0xE8864A43),
        ("jfc5_a8.bin", 0x2000, 0x0539F328),
        ("jfc6_a9.bin", 0x2000, 0x1DA2AD6E),
        ("jfs3_c7.bin", 0x2000, 0xAEACF6DB),
        ("jfs4_d7.bin", 0x2000, 0x206D954C),
        ("jfs5_e7.bin", 0x2000, 0x1EB87A6E),
        ("jfs1_j3.bin", 0x1000, 0x235A2893),
        ("jfs2_p4.bin", 0x1000, 0xD0FA5D5F),
    ],
}


def load_archive_entries(zip_paths: List[pathlib.Path]) -> Tuple[Dict[str, bytes], Dict[int, Tuple[str, bytes]]]:
    by_name: Dict[str, bytes] = {}
    by_crc: Dict[int, Tuple[str, bytes]] = {}
    for zp in zip_paths:
        if not zp.is_file():
            raise FileNotFoundError(f"ZIP archive not found: {zp}")
        with zipfile.ZipFile(zp, "r") as zf:
            for info in zf.infolist():
                if info.is_dir():
                    continue
                data = zf.read(info)
                base = pathlib.Path(info.filename).name.lower()
                crc = zlib.crc32(data) & 0xFFFFFFFF
                by_name[base] = data
                by_crc[crc] = (info.filename, data)
    return by_name, by_crc


def build_rom(zip_paths: List[pathlib.Path], rom_set: str, output_path: pathlib.Path, skip_crc: bool = False) -> None:
    if rom_set not in ROM_SETS:
        raise ValueError(f"Unknown ROM set '{rom_set}'. Supported: {', '.join(ROM_SETS)}")

    by_name, by_crc = load_archive_entries(zip_paths)
    parts = ROM_SETS[rom_set]
    packed = bytearray()

    for expected_name, expected_size, expected_crc in parts:
        data = None
        matched_via = expected_name

        # Prefer exact CRC32 match (handles renamed MAME ROMs automatically)
        if expected_crc in by_crc:
            matched_via, data = by_crc[expected_crc]
        elif expected_name.lower() in by_name:
            data = by_name[expected_name.lower()]
            actual_crc = zlib.crc32(data) & 0xFFFFFFFF
            if not skip_crc and actual_crc != expected_crc:
                raise ValueError(
                    f"CRC32 mismatch for {expected_name}: got 0x{actual_crc:08x}, "
                    f"expected 0x{expected_crc:08x}"
                )
        else:
            raise FileNotFoundError(
                f"Missing ROM '{expected_name}' (CRC32 0x{expected_crc:08x}) in {[str(p) for p in zip_paths]}"
            )

        if len(data) != expected_size:
            raise ValueError(
                f"Size mismatch for {expected_name} ({matched_via}): got {len(data)} bytes, "
                f"expected {expected_size} bytes"
            )

        actual_crc = zlib.crc32(data) & 0xFFFFFFFF
        print(f"  [OK] {expected_name:<12} ({len(data):5d} B, CRC32=0x{actual_crc:08x}) <- {matched_via}")
        packed.extend(data)

    if len(packed) != EXPECTED_TOTAL_SIZE:
        raise RuntimeError(f"Internal error: packed size {len(packed)} != {EXPECTED_TOTAL_SIZE}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_bytes(packed)
    out_crc = zlib.crc32(packed) & 0xFFFFFFFF
    print(f"\nWrote {output_path} ({len(packed)} bytes / 0x{len(packed):X}, CRC32=0x{out_crc:08x})")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Build Analogue Pocket junofrst.rom from MAME junofrst.zip"
    )
    parser.add_argument(
        "zips",
        nargs="+",
        type=pathlib.Path,
        help="Path(s) to MAME ROM zip(s), e.g. junofrst.zip (and junofrstg.zip for Gottlieb set)",
    )
    parser.add_argument(
        "-s", "--set",
        dest="rom_set",
        default="junofrst",
        choices=sorted(ROM_SETS.keys()),
        help="MAME ROM set to build (default: junofrst)",
    )
    parser.add_argument(
        "-o", "--output",
        type=pathlib.Path,
        default=pathlib.Path("dist/Assets/junofirst/common/junofrst.rom"),
        help="Output .rom path (default: dist/Assets/junofirst/common/junofrst.rom)",
    )
    parser.add_argument(
        "--skip-crc",
        action="store_true",
        help="Skip CRC32 verification (not recommended)",
    )
    args = parser.parse_args()

    try:
        print(f"Building Analogue Pocket ROM for set '{args.rom_set}'...")
        build_rom(args.zips, args.rom_set, args.output, skip_crc=args.skip_crc)
        return 0
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
