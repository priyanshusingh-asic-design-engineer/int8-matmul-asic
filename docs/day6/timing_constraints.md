
# Day 6 - Timing Constraints

## Project
RTL-to-GDSII Physical Design and PPA Optimization
of an INT8 Matrix-Multiply Accelerator.

## Technology
- PDK: SKY130HD
- Library: sky130_fd_sc_hd
- Nominal Liberty corner: TT_025C_1v80

## Clock Configuration
- Clock name: core_clk
- Clock port: clk
- Clock period: 10 ns
- Target frequency: 100 MHz

## Clock Uncertainty
- Setup uncertainty: 0.20 ns
- Hold uncertainty: 0.05 ns

Both values are initial assumptions.

## Input Constraints
- Maximum input delay: 2.0 ns
- Minimum input delay: 0.2 ns
- Maximum input transition: 0.1 ns
- Minimum input transition: 0.05 ns

## Output Constraints
- Maximum output delay: 2.0 ns
- Minimum output delay: 0.2 ns

## Design Rule
- Initial maximum transition: 0.5 ns
- Must be checked against actual library limits.

## Reset
- rst_n is synchronous and active-low.
- It is included in the input timing constraints.
- No false-path exception is applied.

## Timing Assumptions
Input/output delays and uncertainty are provisional
block-level assumptions, not measured interface values.

External output load has not yet been specified.

## Deliverable
constraints/int8_matmul_accelerator.sdc
