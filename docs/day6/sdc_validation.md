# Day 6 - SDC Validation Report

## Design
INT8 Matrix-Multiply Accelerator

## Technology
- PDK: SKY130HD
- Library: sky130_fd_sc_hd
- Timing corner: TT, 25C, 1.80V
- Liberty time unit: 1ns

## Clock
- Clock name: core_clk
- Clock period: 10ns
- Target frequency: 100MHz

## Clock Uncertainty
- Setup: 0.20ns
- Hold: 0.05ns

## Interface Constraints
- Maximum input delay: 2.0ns
- Minimum input delay: 0.2ns
- Maximum output delay: 2.0ns
- Minimum output delay: 0.2ns

## Tool
- OpenSTA: 2.0.17

## Validation Results
- Liberty loading: PASS
- Design linking: PASS
- SDC parsing: PASS
- Clock creation: PASS
- Port collections: PASS

## Validation Scope
The SDC was validated against a temporary
interface shell.

Actual timing analysis using a mapped
accelerator netlist remains pending.

## Files
- constraints/int8_matmul_accelerator.sdc
- reports/day6/opensta_sdc_validation.log
- reports/day6/validate_sdc.tcl
- reports/day6/sdc_port_stub.v
