# Juno First for Analogue Pocket (openFPGA)

Analogue Pocket openFPGA port of **Juno First** (Konami, 1983), based on the [MiSTer-devel/Arcade-JunoFirst_MiSTer](https://github.com/MiSTer-devel/Arcade-JunoFirst_MiSTer) RTL and the Analogue Pocket Framework (APF v1.1).

## Architecture Overview

- **Target FPGA**: Intel Cyclone V `5CEBA4F23C8` (Analogue Pocket main FPGA)
- **Zero External RAM Needed**: All 104 KB of arcade ROMs, 32 KB VRAM, 4 KB Work RAM, and 1 KB Sound RAM reside in internal Cyclone V M10K Block RAM.
- **Dual-PLL Clocking** (from Pocket `clk_74a` = `74.25 MHz`):
  - `mf_pllbase`: `49.152 MHz` main system clock, `6.144 MHz` pixel clock (`0°` and `90°` shifted for Pocket's scaler).
  - `mf_pllsound`: exact `8.000 MHz` fractional-N PLL clock for the i8039 sound MCU (preserving the Cyclone V cold-boot settle FSM in `JunoFirst_SND.sv`).
- **Video**: Native `256×224` vertical raster rotated `90°` CW via Pocket's hardware scaler (`8:7` aspect), with Paulb-nl's accurate 5-bit-to-8-bit weighted resistor DAC color table and an optional `180°` screen flip in the Core Settings menu.
- **Audio**: Signed 16-bit mixed AY-3-8910 + 8-bit R2R DAC output bridged to Pocket's 48 kHz I2S DAC via `sound_i2s`.
- **Single-ROM Packing**: All 14 arcade ROMs (Program, Banked, Blitter, Z80 Sound, and i8039 MCU) are packed sequentially into a single 106,496-byte (`0x1A000`) `junofrst.rom` and demuxed on-the-fly in `core_top.sv`.

## Controls

| Action | Pocket Handheld | Dock P2 Controller |
|---|---|---|
| Move (4-way) | D-Pad | P2 D-Pad |
| Fire | `A` or `Y` | `A` or `Y` |
| Warp | `B` or `X` | `B` or `X` |
| Insert Coin | `Select` | P2 `Select` |
| 1P Start | `Start` | — |
| 2P Start | `R` (Right Shoulder) | P2 `Start` |
| Pause | Analogue Menu Button | Analogue Menu Button |

## Core Settings (DIP Switches)

Configurable via the Analogue Pocket **Core Settings** (`interact.json`):

- **Lives**: `3` (default), `4`, `5`, `256 (Cheat)`
- **Difficulty**: `1 (Easiest)` (default) through `8 (Hardest)`
- **Cabinet**: `Upright` (default) / `Cocktail`
- **Demo Sounds**: `On` (default) / `Off`
- **Coinage**: `1 Coin / 1 Credit` (default), `Free Play`, `1c/2cr`, `1c/3cr`, `2c/1cr`
- **Flip Screen 180**: `Off` (default) / `On`
- **Service Mode**: `Off` (default) / `On`
- **Reset Core**: Triggers an ~85 ms hardware reset

## Building the Bitstream

Intel Quartus Prime Lite (with Cyclone V device support) or Docker is required to synthesize `bitstream.rbf_r`:

```bash
./build.sh
```

This compiles `src/fpga/ap_core.qpf` (using local `quartus_sh` or `raetro/quartus:pocket` via Docker) and bit-reverses `src/fpga/output_files/ap_core.rbf` into `dist/Cores/openfpga.JunoFirst/bitstream.rbf_r`. A GitHub Actions workflow (`.github/workflows/build.yml`) is also included for cloud builds.

## Building the ROM File (`junofrst.rom`)

No copyrighted ROM files are included in this repository. Supply your own MAME `junofrst.zip` and run:

```bash
python3 tools/mra_build.py /path/to/junofrst.zip
```

This verifies the CRC32 of all 14 ROMs and outputs `dist/Assets/junofirst/common/junofrst.rom` (106,496 bytes).

For the Gottlieb-licensed revision (`junofrstg`), pass both archives:

```bash
python3 tools/mra_build.py /path/to/junofrst.zip /path/to/junofrstg.zip --set junofrstg
```

## Installing on Analogue Pocket

1. Build `bitstream.rbf_r` (`./build.sh`) and `junofrst.rom` (`tools/mra_build.py`).
2. Copy the contents of `dist/` (`Assets/`, `Cores/`, and `Platforms/`) to the root of your Analogue Pocket microSD card:
   - `/Assets/junofirst/common/junofrst.rom`
   - `/Cores/openfpga.JunoFirst/bitstream.rbf_r` and `*.json`
   - `/Platforms/junofirst.json`
3. Launch **openFPGA → Arcade → Juno First** on your Pocket.

## Credits & Licenses

- **Juno First MiSTer Core RTL**: Rodimus, Ace, Dar, Sorgelig, Ash Evans, Artemio Urbina, Kitrinx, Paulb-nl, Jotego (`jt49` / `jtframe`), Daniel Wallner (`T80`), Arnim Läuger (`T48`/`i8039`), Greg Miller (`MC6809`) — see individual headers in `src/fpga/rtl/`.
- **Analogue Pocket Framework (`src/fpga/apf/`)**: Analogue Enterprises Limited (APF EULA).
- **APF Helpers (`data_loader.sv`, `sound_i2s.sv`, `sync_fifo.sv`)**: Adam Gastineau (MIT License).
- **Pocket Core Integration & Tools**: MIT License (see `LICENSE`).
