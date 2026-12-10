# INT8 Matrix Multiplier – Baseline Manifest

## 1. Baseline identification

Baseline ID: BASELINE_2026-12-10
Design: INT8 Matrix Multiply Accelerator
Top module: int8_matmul_accelerator
Architecture: 8x8 signed INT8 matrix multiplication
Technology: SKY130HD

## 2. Source revision

Day 8 source revision: cbd8472
Branch: main

The Day 9 baseline-freeze commit and Git tag identify
the frozen repository checkpoint.

## 3. Design configuration

- Matrix dimensions: 8x8
- Input width: signed 8-bit
- Output width: signed 19-bit
- MAC lanes: 8
- Target clock: 10 ns
- Target frequency: 100 MHz

## 4. Technology library

SKY130HD
Library corner: TT, 25C, 1.8V

Liberty:
flow/platforms/sky130hd/lib/
sky130_fd_sc_hd__tt_025C_1v80.lib

## 5. Tool versions

- Yosys: 0.52
- OpenSTA: 2.0.17
- Verilator: 5.032

## 6. Synthesis baseline

Mapped netlist:
results/day7/int8_matmul_accelerator_mapped.v

Synthesis report:
reports/day7/yosys_synthesis.log

Mapped cell area:
120426.7488 Liberty area units

Mapped sequential cells:
2684

## 7. Pre-layout timing baseline

STA netlist:
results/day8/int8_matmul_accelerator_sta.v

Setup report:
reports/day8/setup_paths.rpt

Hold report:
reports/day8/hold_paths.rpt

WNS:
-9.493 ns

TNS:
-938.802 ns

Clock period:
10 ns

Critical path:
u_controller.k_idx[0] ->
MAC lane 0 product_pipe[15]

## 8. Baseline limitations

These measurements are pre-layout results.

No placement, clock-tree synthesis, routing,
or extracted parasitics are included.

The design has not achieved timing closure.

The baseline is intended for comparison against
future synthesis and physical-design experiments.
