# Top-Level Interface Contract — Day 2 Baseline

This document supersedes the Day 1 interface proposal. The baseline uses a simple input load interface, a start/done control interface, and an address-based synchronous result-read interface. It is not an AXI/APB subsystem.

## 1. Clock and reset

| Signal | Direction | Width | Contract |
|---|---|---:|---|
| `clk` | input | 1 | Accelerator clock |
| `rst_n` | input | 1 | Synchronous, active-low reset; sequential logic checks `!rst_n` at the rising edge |

## 2. Matrix load channel

| Signal | Direction | Width | Contract |
|---|---|---:|---|
| `load_valid` | input | 1 | Host requests a matrix write |
| `load_ready` | output | 1 | High when a write can be accepted |
| `matrix_sel` | input | 1 | 0 selects A; 1 selects B |
| `load_addr` | input | 6 | Flat row-major element address 0–63 |
| `load_data` | input | 8 | Signed INT8 two's-complement bit pattern |

A write is accepted on a rising edge when `load_valid && load_ready` are high. Address mapping is `address = 8*row + column`. The host can write elements in any order.

`load_ready` is high in IDLE while `start` is low. The host must write all 64 A entries and all 64 B entries before starting a computation. The baseline does not implement loaded-bit tracking. If `start` and `load_valid` are asserted together, `start` has priority and the load is not accepted.

## 3. Compute control

| Signal | Direction | Width | Contract |
|---|---|---:|---|
| `start` | input | 1 | Start the matrix multiplication; accepted only in IDLE |
| `busy` | output | 1 | High in COMPUTE and DRAIN |
| `done` | output | 1 | One-cycle high indication in DONE after all 64 outputs have been written |

A new start invalidates the previous result. Start requests while not in IDLE are ignored. Computation uses the previously loaded A and B matrices.

## 4. Result read channel

| Signal | Direction | Width | Contract |
|---|---|---:|---|
| `rd_en` | input | 1 | Request a result read |
| `rd_addr` | input | 6 | Flat row-major C address 0–63 |
| `rd_data` | output | 19 | Signed 19-bit result |
| `rd_valid` | output | 1 | One-cycle pulse when `rd_data` is valid |

A read is accepted when `rd_en` is high, `result_complete` is high, the FSM is in IDLE or DONE, and `start` is low. `rd_data` is captured on the accepting edge; `rd_valid` is asserted for the following cycle. The host samples `rd_data` when `rd_valid` is high. Reads during an incomplete computation are ignored.

The C bank remains readable after `done` until a new input write or new start invalidates `result_complete`. Address mapping is `address = 8*row + column`.

## 5. Reset and data validity

Reset clears control state, counters, `product_valid`, `result_complete`, `rd_valid`, and accumulator registers. Matrix and product data arrays are not reset. The host must load A and B before starting; the product pipeline is only consumed when `product_valid` is high; the C bank is only readable when `result_complete` is high.

## 6. Host sequencing requirements

1. Assert `rst_n=0` for at least one active clock edge, then deassert it synchronously.
2. Write all 64 elements of A and all 64 elements of B using `load_valid && load_ready` transfers.
3. Assert `start` in IDLE for one rising edge.
4. Wait for `done`.
5. Read C entries using `rd_en` and `rd_addr`; wait for `rd_valid` before sampling each `rd_data`.
6. Do not issue a load write and result read in the same cycle in the baseline testbench.

## 7. Interface changes versus Day 1 proposal

The Day 1 proposal used a result stream with `result_valid/result_ready`. Day 2 replaces that with `rd_en/rd_addr/rd_data/rd_valid`. The reason is to keep the initial controller and verification environment simple while still allowing all 64 outputs to be inspected. The final RTL must match this Day 2 contract unless a documented design review changes it.
