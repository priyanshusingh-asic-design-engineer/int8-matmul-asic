# Day 1 — Project scope and initial assumptions

## 1. Objective

Implement an 8 × 8 signed INT8 matrix-multiply accelerator and take the same design through synthesis, floorplanning, placement, clock-tree synthesis, routing, parasitic extraction, timing analysis, and available physical-verification checks. Use the project to study and document PPA and physical-design trade-offs on SKY130HD.

## 2. Functional definition

For row and column indices `i`, `j` in `[0, 7]`:

`C[i][j] = Σ(k = 0..7) A[i][k] × B[k][j]`

- `A` and `B` are each 8 × 8 matrices.
- Each input element is signed 8-bit two's-complement.
- Elements are assumed to be loaded in row-major order.
- The first implementation will retain the full signed accumulated result; quantization, rounding, and saturation are outside the initial functional scope.

### Initial result-width calculation

A signed INT8 product requires 16 bits. Each output is a sum of eight such products. The largest positive sum is `8 × (-128 × -128) = 131072`, which does not fit in signed 18-bit two's-complement (maximum 131071). A signed 19-bit result can represent this value. Therefore, 19 bits is the initial exact output/accumulator width for the specified 8-term dot product.

This is a width calculation, not a commitment to a particular multiplier or adder architecture. Day 2 will confirm the implementation details.

## 3. Initial physical-design target

- Technology platform: SkyWater SKY130HD (`sky130hd`).
- Initial clock period target: 10 ns (100 MHz).
- The clock target is an experiment target, not a claim that timing closure has already been achieved.
- Exact Liberty file, PVT corner, RC corner, and clock uncertainty must be taken from the existing local flow and documented before timing results are compared.

## 4. Scope boundaries

Included:
- Synthesizable SystemVerilog accelerator RTL.
- Functional simulation and self-checking verification.
- Synthesis and physical implementation through GDSII where the installed platform supports it.
- Timing, area, wirelength, congestion, and available physical-verification analysis.
- Tcl/Python scripts for reproducible experiments and result collection.

Not included in the first version:
- A complete processor-based SoC.
- A standard bus subsystem such as AXI.
- A face-recognition or other application-level workload.
- Quantization or saturation logic beyond the raw INT8 matrix-multiply operation.

## 5. Day 2 decisions still open

- Number of MAC units and degree of parallelism.
- Sequential/reused MAC versus partially or fully parallel architecture.
- Input, partial-sum, and output storage organization.
- Exact FSM and handshake cycle behavior.
- Pipeline boundaries and target initiation interval / latency.
- Whether the selected PDK library and flow impose design-specific restrictions.
