# VGA Color Bar Generator on Basys3

This project implements a VGA Color Bar Generator in VHDL on the Digilent Basys3 FPGA development board. The design generates VGA timing and displays eight vertical color bars at a resolution of 640×480 using a 25 MHz pixel clock.

The original design has been revised to improve clock management, reset synchronization, output timing, and FPGA implementation quality.

## Features

- 640×480 VGA resolution at approximately 60 Hz (59.52 Hz).
- MMCM-based 25 MHz pixel clock generation using Xilinx Clocking Wizard.
- Global clock distribution through BUFG resources.
- Independent two-stage reset synchronizers with ASYNC_REG attributes.
- Synchronous reset architecture in the pixel clock domain.
- Horizontal and vertical synchronization (HSYNC / VSYNC).
- Eight vertical color bars with 12-bit RGB output.
- Registered RGB, HSYNC, and VSYNC outputs.
- Clock constraint management and corrected VGA pin assignments.
- Automated synthesis, implementation, bitstream generation, and reporting using Tcl.

## Hardware and Development Environment

| Parameter | Specification |
|---|---|
| FPGA Board | Digilent Basys3 |
| FPGA Device | Artix-7 XC7A35T-1CPG236 |
| HDL | VHDL |
| Design Tool | Vivado 2025.2 |
| System Clock | 100 MHz |
| Pixel Clock | 25 MHz |
| Resolution | 640×480 |
| Color Depth | 12-bit RGB (RGB444) |
| Refresh Rate | 59.52 Hz |
| Output Latency | 1 pixel clock cycle |

## System Architecture

The 100 MHz board clock is converted to a 25 MHz pixel clock using an MMCM. Independent reset synchronizers handle the external reset and MMCM LOCKED signal before releasing the pixel clock domain from reset.

The VGA Controller generates pixel coordinates, synchronization signals, and the video enable signal. The Color Bar Generator divides the active display area into eight 80-pixel-wide regions.

RGB and synchronization signals are registered with equal latency to maintain signal alignment and reduce combinational output glitches.

```mermaid
flowchart TD
    A[100 MHz Board Clock] --> B[Clocking Wizard - MMCM / BUFG]
    B -->|25 MHz Pixel Clock| E[VGA Controller]

    C[External Reset] --> B
    C --> D[Reset Synchronization]
    B -->|LOCKED| D
    B -->|25 MHz| D
    D -->|Pixel Reset| E

    E -->|Pixel Coordinates / Video Enable| F[Color Bar Generator]
    E -->|HSYNC / VSYNC| G[Output Registers]
    F -->|RGB444| G
    B -->|25 MHz| G
    D -->|Pixel Reset| G

    G --> H[VGA Monitor]
```

## VGA Timing Parameters

| Parameter | Horizontal | Vertical |
|---|---:|---:|
| Active Display | 640 | 480 |
| Front Porch | 16 | 10 |
| Sync Pulse | 96 | 2 |
| Back Porch | 48 | 33 |
| Total | 800 | 525 |
| Sync Polarity | Active Low | Active Low |

## FPGA Implementation Results

Post-route implementation results obtained using Vivado 2025.2.

### Resource Utilization

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUT | 29 | 20,800 | 0.14% |
| Flip-Flop | 38 | 41,600 | 0.09% |
| DSP48E1 | 0 | 90 | 0% |
| BRAM | 0 | 50 | 0% |
| BUFG | 2 | 32 | 6.25% |
| MMCM | 1 | 5 | 20% |

### Timing Analysis

| Parameter | Result |
|---|---:|
| Worst Negative Slack (WNS) | +36.095 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.122 ns |
| Total Hold Slack (THS) | 0 ns |
| Setup Violations | 0 |
| Hold Violations | 0 |
| Unconstrained Internal Endpoints | 0 |
| DRC Violations | 0 |
| Methodology Violations | 0 |

All defined timing constraints are met, and bitstream generation has been completed successfully. External VGA output timing requirements have not been explicitly constrained.

## Design Improvements

Compared with the initial implementation, the revised design introduces:

- Replacement of the fabric-based clock divider with MMCM-based clock generation.
- Improved reset architecture with asynchronous assertion and synchronous deassertion.
- Synchronous reset implementation in the VGA Controller.
- Registered and latency-aligned VGA outputs.
- Resolution of duplicate clock definitions and clock constraint overrides.
- Elimination of previously reported DRC and methodology violations.

## Implementation and Hardware Status

The original version was tested on the Digilent Basys3 FPGA development board.

The revised version has successfully completed synthesis, implementation, static timing analysis, and bitstream generation. Hardware validation of the revised version is pending.
