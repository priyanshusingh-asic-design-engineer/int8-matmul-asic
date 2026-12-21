
# Day 6: Timing Constraints

## Objective
Create the initial SDC file for the INT8 matrix-multiplication accelerator.

## Design Information
- Top module: int8_matmul_accel
- Matrix size: 8x8
- Input precision: Signed INT8
- Accumulator width: 19 bits
- Output width: 32 bits

## Clock Constraints
- Clock name: core_clk
- Clock period: 10 ns
- Target frequency: 100 MHz

## Clock Uncertainty
- Setup uncertainty: 0.20 ns
- Hold uncertainty: 0.05 ns

## I/O Timing Assumptions
- Maximum input delay: 1.0 ns
- Minimum input delay: 0.1 ns
- Maximum output delay: 1.0 ns
- Minimum output delay: 0.1 ns

These are initial interface timing assumptions.

## Design Rule Constraints
- Maximum fanout: 16
- Maximum transition: 0.500 library time units (provisional)

## Important Notes
- rst_n is a synchronous active-low reset.
- Reset is included in the input timing constraints.
- No false-path exceptions have been defined.
- Maximum transition must be validated against the selected Liberty library.

## Deliverables
- constraints/int8_matmul_accel.sdc
- docs/day6_timing_constraints.md
