# RTL-to-GDSII Physical Design and PPA Optimization of an INT8 Matrix-Multiply Accelerator

## Project objective

Design and implement a small signed INT8 matrix-multiply accelerator in synthesizable SystemVerilog, then take the same design through an open-source RTL-to-GDSII flow using the SkyWater SKY130HD platform. Study and document measured area, timing, wirelength/congestion, and available physical-verification trade-offs.

All PPA and timing results must come from actual tool runs. No result is assumed in advance.

## Day 1 baseline scope

| Item | Initial definition |
|---|---|
| Accelerator | 8 × 8 INT8 matrix-multiply accelerator |
| Operation | `C = A × B` |
| Inputs | Two 8 × 8 signed two's-complement INT8 matrices |
| Matrix loading order | Row-major |
| Output | 8 × 8 signed, full-precision results; initial width 19 bits |
| Integration scope | Standalone accelerator IP, not a complete SoC |
| Initial clock target | 10 ns period (100 MHz), experimental target only |
| RTL | SystemVerilog |
| Technology | SkyWater SKY130HD (`sky130hd`) |
| Synthesis | Yosys |
| Physical implementation | OpenROAD (executable verification deferred) |
| Timing analysis | OpenSTA / OpenROAD-integrated STA |
| Automation | Python and Tcl |

The 19-bit result width is the mathematical starting point for an exact sum of eight signed INT8 products. The Day 2 architecture baseline is eight row-parallel MAC lanes, signed 16-bit products, signed 19-bit accumulators/results, a registered-product/accumulate pipeline, and a four-state controller. See [`docs/architecture.md`](docs/architecture.md).

## Interface proposal

The Day 2 baseline uses a simple matrix-load interface, start/done control, and address-based synchronous result reads rather than a full AXI interface. The initial project commit was successfully pushed to the GitHub `main` branch. See [`docs/interface_contract.md`](docs/interface_contract.md) and [`docs/architecture.md`](docs/architecture.md).

## Technology and toolchain record

The project reuses the existing local ORFS/SKY130HD installation; no reinstall was requested. The local platform configuration was inspected and recorded in [`docs/technology_config.md`](docs/technology_config.md). Actual tool-version findings are in [`docs/tool_versions.txt`](docs/tool_versions.txt).

**Day 1 limitation:** Yosys, OpenSTA, and Verilator were found. The OpenROAD source tree is present, but the OpenROAD executable was not found in the checked install path or PATH. Building OpenROAD and running the GCD smoke test are deferred. The RC setup files were identified, but a named RC corner was not established. Do not treat the present record as proof that the full physical flow is runnable.

## Repository map

```text
rtl/             Synthesizable SystemVerilog RTL
 tb/              Testbench and test vectors
constraints/     SDC and timing constraints
flow/            Yosys / OpenROAD / STA flow scripts
scripts/         Tool-version capture and automation scripts
floorplan/       Floorplan configurations and experiment records
placement/       Placement configurations and snapshots
timing_closure/  Setup / hold timing case studies
reports/         Tool reports
results/         Run logs, CSVs, and experiment summaries
images/          Layout, timing, and congestion screenshots
docs/            Scope, interface, technology, and project notes
```

## Day 1 status

- [x] Project objective and scope documented
- [x] Initial matrix/data-format/clock assumptions documented
- [x] Proposed top-level interface documented
- [x] SKY130HD platform and primary Liberty/LEF configuration identified
- [x] Actual available tool versions recorded
- [x] Repository skeleton and Day 1 completion record prepared
- [x] Initial Git commit pushed to GitHub `main`
- [ ] OpenROAD executable build and GCD smoke test (deferred)
- [ ] Named RC extraction corner confirmation (deferred)

See [`docs/day1_completion_record.md`](docs/day1_completion_record.md) for the Day 1 closeout and exact Git commands.

## Measurement policy

Keep the original baseline configuration and raw reports. Change one major variable at a time in controlled experiments. Record the tool, platform, library, corner, constraints, and configuration for every QoR result. Never put estimated values in measured-results tables.

## Day 2 architecture baseline

- [x] Eight parallel MAC lanes, computing one output row at a time
- [x] Signed 16-bit product and signed 19-bit accumulator/output
- [x] Register-based logical A/B/C storage organization
- [x] Registered-product stage followed by accumulation stage
- [x] Eight issue cycles plus one DRAIN cycle per output row (72 compute/drain cycles total)
- [x] IDLE / COMPUTE / DRAIN / DONE FSM
- [x] Load/start/address-based result-read interface contract
- [x] Timing endpoint groups and candidate critical paths documented

See [`docs/day2_completion_record.md`](docs/day2_completion_record.md) for the Day 2 closeout.

## Next milestone

**Day 3:** implement the multiplier and eight-lane datapath in synthesizable SystemVerilog, following the signed-width, operand-selection, product-pipeline, and accumulator rules in `docs/architecture.md`.
