# Day 2 — Architecture Definition Completion Record

## Completed design decisions

- [x] Matrix operation defined: `C[i][j] = sum(k=0..7) A[i][k] * B[k][j]`.
- [x] Input element format fixed as signed INT8.
- [x] Product width established as signed 16-bit.
- [x] Accumulator/output width established as signed 19-bit, including the positive endpoint check that rules out 18 bits.
- [x] Baseline microarchitecture selected: eight parallel MAC lanes, computing one output row at a time.
- [x] Operand reuse/dataflow defined: broadcast `A[row][k]` to all lanes and provide `B[k][lane]` to each lane.
- [x] Logical matrix, accumulator, product-pipeline, and output storage organization documented.
- [x] Two-stage arithmetic pipeline defined: registered multiplier products followed by accumulation.
- [x] Exact row schedule defined: eight product-issue cycles plus one DRAIN cycle.
- [x] Compute/drain latency calculated: 72 cycles for all eight rows, excluding matrix load and result read.
- [x] Four-state control FSM defined: IDLE, COMPUTE, DRAIN, DONE.
- [x] Load/start/read interface and handshake assumptions documented.
- [x] Timing endpoint groups and candidate critical paths identified.
- [x] Block diagram and FSM transition diagram added to `docs/architecture.md`.

## Architecture deliverables

- `docs/architecture.md` — full architecture specification, datapath, widths, schedule, FSM, block diagram, timing endpoints, and design trade-offs.
- `docs/interface_contract.md` — finalized Day 2 top-level interface contract; supersedes the Day 1 proposal.

## Not included in Day 2

- Synthesizable RTL implementation (scheduled for Day 3 and Day 4).
- Functional simulation/testbench (scheduled for Day 5).
- OpenROAD executable build and physical-flow smoke test (deferred from Day 1).
- Measured area, timing, congestion, power, or GDSII results (not yet run).

## Review note

The 72-cycle compute/drain schedule assumes a one-cycle product pipeline, eight issue cycles per row, one DRAIN cycle per row, and simultaneous final accumulation plus C-bank write using `final_sum = accumulator + sign_extended_last_product`. RTL must preserve this ordering with nonblocking-assignment-safe logic. If implementation changes the schedule, update the architecture document and regression tests.

**Status:** Day 2 architecture documentation is complete and ready to be committed after the user copies the files into the EDA-machine repository.
