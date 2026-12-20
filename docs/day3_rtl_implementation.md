# Day 3 - INT8 MAC Datapath Implementation

## 1. RTL Modules

- mac_pe.sv
- mac_array.sv

## 2. MAC Processing Element

- Signed 8-bit multiplier
- 16-bit signed product
- Sign extension to 19 bits
- 19-bit accumulator
- Synchronous active-low reset
- Accumulator clear
- MAC enable

## 3. MAC Array

- 8x8 PE configuration
- 64 MAC processing elements
- Row operand broadcast
- Column operand broadcast
- 64 independent accumulators
- 1216 accumulator state bits

## 4. Verification Results

### MAC PE
- Verilator lint: PASS
- Yosys structural synthesis: PASS
- Yosys check: 0 problems

### MAC Array
- Verilator lint: PASS
- Yosys structural synthesis: PASS
- Yosys check: 0 problems

## 5. Yosys Generic Synthesis Statistics

- 64 multipliers ($mul)
- 64 adders ($add)
- 64 register banks ($sdffe)
- 1216 accumulator bits

## 6. Limitations

- Functional simulation of the complete array is pending.
- Technology mapping is not performed.
- Physical implementation and PPA analysis are pending.
- Controller and matrix storage integration are pending.

## 7. Next Milestone

Day 4 - Implement accelerator controller and
matrix operand-loading/sequencing logic.
