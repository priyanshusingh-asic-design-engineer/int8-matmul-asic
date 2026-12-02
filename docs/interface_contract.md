# Proposed top-level interface contract (Day 1)

This is the initial interface proposal for discussion and refinement on Day 2. It is intentionally a simple accelerator-IP interface, not a full AXI/APB subsystem.

## 1. Clock and reset

| Signal | Direction | Initial width | Purpose |
|---|---:|---:|---|
| `clk` | input | 1 | Accelerator clock |
| `rst_n` | input | 1 | Active-low reset; initially proposed synchronous deassertion/assertion behavior to be confirmed in RTL specification |

## 2. Matrix loading channel

| Signal | Direction | Initial width | Purpose |
|---|---:|---:|---|
| `load_valid` | input | 1 | Input data beat is valid |
| `load_ready` | output | 1 | Accelerator can accept a load beat |
| `matrix_sel` | input | 1 | Select matrix A or B |
| `load_data` | input | 8 | Signed INT8 matrix element |

Proposed transfer rule: a matrix element is accepted on a rising clock edge when `load_valid && load_ready` are both high. The host supplies 64 elements for each matrix in row-major order. `matrix_sel` selects which matrix receives the beat. Exact behavior for restarting/reloading a matrix and simultaneous control requests will be finalized on Day 2.

## 3. Compute control

| Signal | Direction | Initial width | Purpose |
|---|---:|---:|---|
| `start` | input | 1 | One-cycle request to begin multiplication after both matrices have been loaded |
| `busy` | output | 1 | Accelerator is processing or delivering the current result set |
| `done` | output | 1 | Completion indication; initial proposal is a pulse after the final result transfer |

The controller must define and verify behavior for `start` while busy and `start` before both matrices are loaded. Day 2 will specify whether these requests are ignored or otherwise reported.

## 4. Result channel

| Signal | Direction | Initial width | Purpose |
|---|---:|---:|---|
| `result_valid` | output | 1 | Output result beat is valid |
| `result_ready` | input | 1 | Consumer can accept a result beat |
| `result_data` | output | 19 | Signed, full-precision matrix element |

Proposed transfer rule: a result element is consumed on a rising clock edge when `result_valid && result_ready` are both high. Results are delivered in row-major order. The 19-bit result is signed two's-complement and is not quantized or saturated in the initial version.

## 5. Interface assumptions to freeze on Day 2

- Exact reset semantics and reset values.
- Whether loading A and B is allowed in any order and how a new 64-beat load transaction is identified.
- Whether `load_ready` can remain asserted continuously while the accelerator is idle.
- Exact `start`, `busy`, and `done` timing.
- Whether `busy` remains asserted during result streaming.
- Output ordering and backpressure behavior.
- Handling of invalid or incomplete transactions.

The interface is a proposal, not yet an RTL implementation. Do not write RTL against ambiguous cycle semantics; resolve the items above in the Day 2 architecture/specification review.
