# Day 4 - Accelerator Controller Implementation

## 1. Implemented RTL Modules

- mac_pe.sv
- mac_array.sv
- int8_matmul_accel.sv

## 2. Matrix Storage

- Matrix A: 64 x 8 bits
- Matrix B: 64 x 8 bits
- Register-based storage
- Separate 64-bit validity bitmap for each matrix
- Row-major addressing

## 3. Controller FSM

States:
- IDLE
- COMPUTE

Control signals:
- ready
- busy
- done
- acc_clear
- mac_en
- k_idx

## 4. Operand Selection

For each computation iteration k:

A operand = A[i][k]
B operand = B[k][j]

Operands are broadcast to the 8x8 MAC array.

## 5. Computation

- 64 MAC processing elements
- 8 computation iterations
- 64 output accumulators
- 19-bit accumulator width
- 32-bit output interface

## 6. Output Interface

- 6-bit read address
- Combinational accumulator selection
- 19-bit to 32-bit sign extension
- rd_valid indicates valid output data

## 7. Verilator Verification

Command:
verilator --lint-only -Wall --top-module int8_matmul_accel

Result: PASS
No warnings or errors.

## 8. Yosys Structural Synthesis

Yosys version: 0.68+post

Result:
Found and reported 0 problems.

Hierarchy statistics:
- Multipliers: 64
- Adders: 79
- Comparators: 64
- Multiplexers: 91
- Memories: 2
- MAC PE instances: 64

## 9. Optimization

Removed an unnecessary runtime multiplication
from the accumulator read-address selection.

Final hierarchy contains exactly 64 multiplier
cells corresponding to the MAC array.

## 10. Limitations

- Functional simulation is pending.
- Full technology mapping is pending.
- Physical design and PPA analysis are pending.
- Physical verification is pending.

## 11. Next Milestone

Day 5 - Self-checking functional verification
using directed and random test vectors.
