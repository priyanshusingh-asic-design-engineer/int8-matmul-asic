# Day 2 — Accelerator Architecture Specification

**Project:** RTL-to-GDSII Physical Design and PPA Optimization of an INT8 Matrix-Multiply Accelerator  
**Technology target:** SkyWater SKY130HD (`sky130hd`)  
**Status:** Architecture baseline proposed and documented; ready for RTL planning/review

---

## 1. Functional specification

The accelerator computes a full-precision signed matrix product:

\[
C=A\times B,\qquad C[i][j]=\sum_{k=0}^{7} A[i][k]\,B[k][j]
\]

where `A`, `B`, and `C` are each 8 × 8 matrices. `A` and `B` contain signed two's-complement INT8 values. Each `C[i][j]` is retained as a signed 19-bit result. No output quantization, rounding, clipping, or saturation is performed in this baseline.

### 1.1 Numeric ranges and widths

A signed INT8 operand is in the range [-128, 127]. The product range is [-16256, 16384], so a signed 16-bit product is sufficient.

For an eight-term dot product:

- Maximum positive sum: `8 × (-128 × -128) = 131072`.
- Minimum negative sum: `8 × (-128 × 127) = -130048`.
- Signed 18-bit range: [-131072, 131071], which cannot represent +131072.
- Signed 19-bit range: [-262144, 262143], which safely represents the complete result range.

Therefore:

| Quantity | Width | Signed? |
|---|---:|---|
| A element | 8 | Yes |
| B element | 8 | Yes |
| Multiplier product | 16 | Yes |
| Accumulator | 19 | Yes |
| Stored C element | 19 | Yes |

Each 16-bit product must be sign-extended by three bits before addition to the 19-bit accumulator:

```systemverilog
logic signed [15:0] product_q   [0:7];
logic signed [18:0] product_ext [0:7];

genvar lane;
generate
  for (lane = 0; lane < 8; lane++) begin : gen_product_extend
    assign product_ext[lane] = {{3{product_q[lane][15]}}, product_q[lane]};
  end
endgenerate
```

The RTL implementation must use explicitly signed intermediate signals/casts. Do not rely on implicit signedness or silently truncate the product or accumulator.

## 2. Selected microarchitecture

### 2.1 Baseline: eight-lane row-parallel architecture

The baseline has eight MAC lanes. The lanes calculate the eight columns of one output row in parallel. The controller iterates through the eight `k` terms, then advances to the next output row.

For a selected output row `i`, lane `j` computes:

\[
C[i][j]=\sum_{k=0}^{7}A[i][k]\,B[k][j]
\]

At each issue step `k`:

- One scalar `A[i][k]` is broadcast to the eight multiplier lanes.
- Lane `j` receives `B[k][j]`.
- All eight multipliers calculate one product concurrently.
- The product vector is registered.
- The accumulation stage consumes the product vector registered on the previous clock edge.

The eight lanes therefore generate eight products per issue cycle. Across eight rows and eight `k` steps, the design performs 8 × 8 × 8 = 512 scalar multiplications.

### 2.2 Why eight lanes

| Architecture | Multipliers | Accumulators | Design implication |
|---|---:|---:|---|
| One reused MAC | 1 | 1 | Smallest compute datapath, longer execution time |
| Eight parallel MAC lanes | 8 | 8 | Chosen balance of area, throughput, control, and routability |
| Fully parallel 8 × 8 PE array | 64 | 64 | Highest parallelism, larger area and more complex data movement/routing |

The eight-lane design is the project baseline, not a claim that it is globally optimal. Changing the lane count can be a later architecture/PPA experiment, but the baseline must first be implemented and measured.

## 3. Datapath and storage organization

### 3.1 Matrix storage

Use register-based logical storage for the first implementation:

| Storage | Logical organization | Capacity |
|---|---|---:|
| A bank | 64 signed 8-bit elements | 512 bits |
| B bank | 64 signed 8-bit elements | 512 bits |
| C bank | 64 signed 19-bit elements | 1,216 bits |
| Active accumulator bank | 8 signed 19-bit accumulators | 152 bits |
| Product pipeline | 8 signed 16-bit products | 128 bits |

The A and B matrices are stored in row-major order. A flat address maps to matrix coordinates as:

\[
address=8\times row+column
\]

The first implementation does not require an SRAM macro. Synthesis results will establish how the RTL storage is mapped in the chosen flow; do not assume a memory macro is inferred.

### 3.2 Operand selection for one issue step

For row index `row_idx`, reduction index `k_idx`, and constant lane index `j` (0 through 7):

```text
A operand for all lanes = A[row_idx][k_idx]
B operand for lane j   = B[k_idx][j]
```

One A value fans out to eight multiplier inputs. Eight B values are selected, one for each lane. The selected products are registered in parallel.

### 3.3 MAC lane datapath

Each lane contains:

1. Signed 8 × 8 multiplier producing a signed 16-bit product.
2. A 16-bit product pipeline register.
3. Sign extension from 16 bits to 19 bits.
4. A 19-bit accumulation adder.
5. A 19-bit accumulator register.

The arithmetic recurrence is:

\[
acc_{j,next}=acc_j+sign\_extend(product_{j,q})
\]

where `product_j_q` is the product registered on the previous clock edge. The accumulators are cleared at the beginning of each output row.

## 4. Pipeline and exact cycle schedule

### 4.1 Two-stage arithmetic pipeline

- **Stage 1 — Multiply:** selected A and B operands feed eight signed multipliers; their 16-bit products are captured in `product_q[0:7]`.
- **Stage 2 — Accumulate:** the previous cycle's registered products are sign-extended and added to the eight 19-bit accumulators.

A `product_valid` control bit indicates whether the product registers contain a valid vector. It is cleared on reset/start and after the final vector is drained. The product data registers themselves do not need reset because their contents are ignored while `product_valid` is low.

### 4.2 One output row schedule

The first eight cycles issue `k=0` through `k=7`. At each edge after the first, the accumulator consumes the product vector from the previous cycle. The following DRAIN cycle consumes the last product vector and writes the completed output row.

| Relative cycle within row | Product issued into pipeline | Product accumulated at this edge | Other action |
|---:|---:|---:|---|
| 0 | k=0 | None; clear accumulators | Begin output row |
| 1 | k=1 | k=0 | — |
| 2 | k=2 | k=1 | — |
| 3 | k=3 | k=2 | — |
| 4 | k=4 | k=3 | — |
| 5 | k=5 | k=4 | — |
| 6 | k=6 | k=5 | — |
| 7 | k=7 | k=6 | Enter DRAIN after this edge |
| 8 (DRAIN) | None | k=7 | Write all eight final C values for this row |

At the DRAIN edge, the value written to `C[row_idx][j]` is the current accumulator plus the sign-extended final product. In RTL, use the same explicitly sized `final_sum[j]` expression for the accumulator update and C-bank write. This avoids the nonblocking-assignment pitfall of writing the old accumulator value on the same edge that it is updated.

There are eight rows. Each row takes eight issue cycles plus one DRAIN cycle:

\[
8\ rows\times(8\ issue+1\ drain)=72\ execution\ cycles
\]

The 72-cycle figure is compute/drain latency from the first issue edge through the final row's DRAIN edge. `start` is accepted one clock edge before the first issue edge; `done` is asserted in the DONE state immediately after the final DRAIN edge. Matrix loading and result reading are not included in the 72 cycles.

## 5. Control FSM

Use four states:

| State | Behavior |
|---|---|
| IDLE | Accept matrix writes, result reads, or a start request |
| COMPUTE | Issue one eight-product vector per cycle; accumulate the previous valid product vector; iterate `k_idx` from 0 to 7 |
| DRAIN | Accumulate the final registered product vector and write all eight results for the current row |
| DONE | One-cycle completion indication; then return to IDLE |

### 5.1 State transition outline

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> COMPUTE: start accepted
    COMPUTE --> COMPUTE: k_idx != 7
    COMPUTE --> DRAIN: issue k_idx = 7
    DRAIN --> COMPUTE: row_idx != 7 / row_idx++
    DRAIN --> DONE: row_idx == 7 / result_complete = 1
    DONE --> IDLE: one cycle
```

### 5.2 Control registers

| Register | Width | Purpose |
|---|---:|---|
| `row_idx` | 3 | Current output row, 0–7 |
| `k_idx` | 3 | Current reduction term, 0–7 |
| `state` | Implementation-dependent | FSM state |
| `product_valid` | 1 | Validity of registered product vector |
| `result_complete` | 1 | Indicates C bank holds a complete result matrix |

### 5.3 Required sequencing

- A `start` request is accepted only in IDLE. Requests while busy or in DONE are ignored.
- On accepted `start`, clear `result_complete`, set `row_idx=0`, set `k_idx=0`, and clear `product_valid`; enter COMPUTE.
- In COMPUTE, issue one product vector every cycle. On `k_idx=0`, clear all eight accumulators. For `k_idx>0`, accumulate the previously registered product vector while issuing the current vector.
- After issuing `k_idx=7`, enter DRAIN. The DRAIN state consumes the final valid product vector and writes the final eight sums of the row to C.
- After DRAIN, clear `product_valid`. If `row_idx<7`, increment `row_idx`, reset `k_idx=0`, and return to COMPUTE. Otherwise set `result_complete` and enter DONE.
- DONE is one cycle; `done` is high in DONE. Then return to IDLE.

`busy` is high in COMPUTE and DRAIN. It is low in IDLE and DONE. Thus `done` is a one-cycle pulse and is not asserted at the same time as `busy`.

## 6. Top-level interface contract

The interface is a simple accelerator-IP interface, not AXI/APB. The Day 1 streaming-result proposal is superseded by the address-based result read interface below. This avoids requiring a separate output backpressure FSM for the baseline design.

### 6.1 Signal list

| Signal | Direction | Width | Meaning |
|---|---|---:|---|
| `clk` | input | 1 | Accelerator clock |
| `rst_n` | input | 1 | Synchronous, active-low reset |
| `load_valid` | input | 1 | Input matrix write request valid |
| `load_ready` | output | 1 | Input write can be accepted |
| `matrix_sel` | input | 1 | 0 selects A; 1 selects B |
| `load_addr` | input | 6 | Flat row-major element address, 0–63 |
| `load_data` | input | 8 | Signed INT8 bit pattern |
| `start` | input | 1 | Start matrix multiplication |
| `busy` | output | 1 | High in COMPUTE or DRAIN |
| `done` | output | 1 | One-cycle pulse in DONE |
| `rd_en` | input | 1 | Request a C-bank read |
| `rd_addr` | input | 6 | Flat row-major C address, 0–63 |
| `rd_data` | output | 19 | Signed full-precision result |
| `rd_valid` | output | 1 | One-cycle pulse for an accepted read, with `rd_data` valid |

### 6.2 Load protocol

A write is accepted on a rising edge when `load_valid && load_ready` are both high. `load_ready` is high in IDLE when `start` is low. `matrix_sel=0` writes `A[load_addr]`; `matrix_sel=1` writes `B[load_addr]`. The host may write elements in any order using the flat row-major address.

The host must initialize all 64 A entries and all 64 B entries before asserting `start`. The baseline RTL does not include per-element loaded-bit tracking; starting before all entries are initialized is a host/protocol error. A simultaneous `start` and load request is resolved in favor of `start`; the load is not accepted.

### 6.3 Start and completion protocol

`start` is accepted only in IDLE. On acceptance, previously stored result validity is cleared. `busy` indicates the active compute/drain period. `done` is high for one cycle after the final output row is written. The C bank remains available for reads after completion until a new input write or new start invalidates `result_complete`.

### 6.4 Result read protocol

A read is accepted when `rd_en` is high, `result_complete` is high, and the controller is in IDLE or DONE; `start` must be low. `rd_data` is captured from `C[rd_addr]` on the accepting clock edge, and `rd_valid` is asserted for the following cycle. The host should wait for `rd_valid` before sampling `rd_data`. Reads while a result is incomplete or while computing are ignored (`rd_valid=0`). The result remains in row-major order, with flat address `8*row+column`.

A load write and result read must not be requested on the same cycle in the baseline protocol. If both are asserted, the RTL should give the accepted load write priority and suppress `rd_valid` for that cycle. This is a protocol simplification, not a fundamental memory limitation.

### 6.5 Reset behavior

Reset is synchronous and active-low: the sequential logic tests `if (!rst_n)` on the rising edge of `clk`. Reset the FSM, counters, `product_valid`, `result_complete`, `rd_valid`, and accumulator registers. The A, B, C, and product data arrays do not need reset. A/B data must be loaded before the first start; C reads are blocked until `result_complete` is set; product data is ignored when `product_valid` is low. This avoids resetting large storage arrays unnecessarily.

## 7. Timing endpoints and likely critical paths

The architecture has several register-to-register paths to inspect after synthesis and placement. These are candidate paths, not measured critical paths; STA will determine which is worst.

| Candidate path | Launch point | Combinational logic | Capture point | Why it matters |
|---|---|---|---|---|
| Multiply path | A/B storage registers | Read muxing + signed multiplier | Product pipeline registers | Likely deep arithmetic path; A broadcast and B selection add routing/load |
| Accumulate path | Product pipeline + accumulator registers | Sign extension + 19-bit adder | Accumulator registers | Feedback path repeated for each K step |
| Final store path | Accumulator/product registers | Final 19-bit sum and C write decode | C storage registers | DRAIN path includes final addition and row/column write selection |
| Control path | FSM/counter registers | Decode, increment, enable generation | FSM/counter/data registers | High-fanout enables and address selection can affect timing |
| Result read path | C storage registers | Read mux | `rd_data` register | 64:1 address selection can become a path to inspect |

For physical-design analysis, also watch:

- Fanout of the broadcast `A[row_idx][k_idx]` operand to eight multipliers.
- B-bank read selection feeding eight separate multiplier lanes.
- Accumulator feedback and enable/reset muxing.
- Control signals such as `product_valid`, accumulator clear, and row/k enables.
- C-bank write decoding and the 19-bit result bus.

Do not label any of these as the actual critical path until a timing report supports that conclusion.

## 8. Architecture block diagram

```mermaid
flowchart TB
    IF[Load interface: valid / ready / matrix / address / data]
    AM[A storage: 64 x signed 8-bit]
    BM[B storage: 64 x signed 8-bit]
    SEL[Operand selection: A[row,k] broadcast; B[k,lane]]
    MUL[8 parallel signed 8 x 8 multipliers]
    PQ[8 x 16-bit product pipeline registers]
    ACC[8 sign extensions + 8 x 19-bit adders and accumulators]
    CM[C storage: 64 x signed 19-bit]
    RF[Address-based result read: rd_en / rd_addr / rd_data / rd_valid]
    FSM[Controller FSM: IDLE / COMPUTE / DRAIN / DONE; row_idx; k_idx; product_valid]

    IF --> AM
    IF --> BM
    AM --> SEL
    BM --> SEL
    SEL --> MUL
    MUL --> PQ
    PQ --> ACC
    ACC --> CM
    CM --> RF
    FSM -.-> IF
    FSM -.-> SEL
    FSM -.-> MUL
    FSM -.-> PQ
    FSM -.-> ACC
    FSM -.-> CM
    FSM -.-> RF
```

## 9. Architecture trade-offs and deferred alternatives

The following are intentionally deferred until a working baseline and measurements exist:

- Reducing or increasing the number of MAC lanes.
- Double-buffering A/B to overlap loading and computation.
- SRAM macro inference/instantiation instead of register-based storage.
- Overlapping row boundaries to remove the DRAIN bubble.
- A tree-based dot-product adder instead of sequential accumulation.
- Output quantization, rounding, and saturation.
- AXI/APB or DMA integration.

Each later experiment should change one major variable at a time and preserve the baseline configuration/results.

## 10. Day 2 design assumptions to carry into RTL

1. Matrices are 8 × 8 and row-major.
2. A and B are signed INT8; product is signed 16-bit.
3. Accumulator and output are signed 19-bit, without output quantization.
4. Eight MAC lanes compute one output row at a time.
5. Multiplication is registered; accumulation consumes the previous cycle's product vector.
6. A row takes eight issue cycles plus one DRAIN cycle; the complete matrix takes 72 compute/drain cycles.
7. Storage is logically register-based; physical mapping will be observed, not assumed.
8. The interface is a simple load / start / address-based result-read interface.
9. Reset is synchronous and active-low.
10. The initial clock target remains 10 ns (100 MHz), to be validated by synthesis and timing analysis.

**Status:** This document is the architecture baseline for the first RTL implementation. Any changes discovered during RTL coding or verification must be recorded here before PPA comparisons are made.
