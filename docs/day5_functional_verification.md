# Day 5: Functional Verification

## Objective
Verify the functional correctness of the INT8 matrix
multiplication accelerator using a self-checking testbench.

## Verification Environment
- Simulator: Verilator 5.032
- Language: SystemVerilog
- Waveform viewer: GTKWave 3.3.126
- DUT: int8_matmul_accel
- Matrix dimensions: 8x8
- Input precision: Signed INT8
- Accumulator width: 19 bits
- Output width: 32 bits

## Test Cases

1. Start gating test:
   Verify that computation cannot start before both
   input matrices are loaded.

2. Maximum positive accumulation:
   Test signed INT8 values of -128 multiplied by -128.

3. Negative accumulation:
   Test signed INT8 values of -128 multiplied by 127.

4. Deterministic test:
   Verify matrix multiplication using a deterministic
   input pattern.

5. Random test:
   Verify matrix multiplication using random input values.

## Reference Model
A software reference model calculates the expected
matrix multiplication results.

Each DUT output is compared against the corresponding
reference result.

## Results
- Start gating: PASS
- Maximum positive accumulation: PASS
- Negative accumulation: PASS
- Deterministic test: PASS
- Random test: PASS

Overall result: ALL FUNCTIONAL TESTS PASSED

## Waveform
Generated waveform:
results/day5_functional.vcd

Waveform inspected using GTKWave.

## Known Limitations
- Register-based matrix storage; no SRAM macros.
- Simple write/read interface; no AXI or APB protocol.
- Fixed baseline matrix size of 8x8.
- Single-cycle MAC architecture without internal pipelining.
- No exhaustive verification of every possible input matrix.
