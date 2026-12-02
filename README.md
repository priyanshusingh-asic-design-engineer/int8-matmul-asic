# RTL-to-GDSII Physical Design and PPA Optimization of an INT8 Matrix-Multiply Accelerator

## Project objective

Design and implement a small INT8 matrix-multiply accelerator in synthesizable SystemVerilog, take it through an open-source RTL-to-GDSII flow using the SkyWater SKY130HD platform, and study physical-design QoR and optimization trade-offs.

The project is intended to produce a reproducible implementation and measured evidence for area, timing, wirelength/congestion, and physical verification. All reported results must come from actual tool runs; no PPA or timing result is assumed in advance.

## Day 1 baseline scope

| Item | Initial project definition |
|---|---|
| Accelerator | 8 × 8 INT8 matrix-multiply accelerator |
| Operation | `C = A × B` |
| Inputs | Two 8 × 8 signed, two's-complement INT8 matrices |
| Matrix storage/loading order | Row-major |
| Output | 8 × 8 signed accumulated results; initial raw output width: 19 bits |
| Integration scope | Standalone accelerator IP, not a complete SoC |
| Initial clock target | 10 ns period (100 MHz), an experimental target to validate |
| RTL language | SystemVerilog |
| Technology platform | SkyWater SKY130HD (`sky130hd`) |
| Synthesis | Yosys |
| Physical implementation | OpenROAD |
| Timing analysis | OpenSTA / OpenROAD-integrated STA |
| Layout inspection | KLayout and/or Magic |
| Automation | Python and Tcl |

The 19-bit result width is a mathematical starting point for an exact sum of eight signed INT8 products. The detailed datapath, MAC parallelism, pipeline, and control implementation are deliberately left for the architecture work on Day 2.

## Proposed top-level interface

The initial interface proposal is a simple load / compute / result-stream protocol rather than a full AXI interface. See [`docs/interface_contract.md`](docs/interface_contract.md). The detailed cycle-level behavior will be finalized during Day 2 before RTL implementation.

## Getting started on your EDA machine

After extracting this folder, initialize Git and capture the local tool versions:

```bash
cd int8-matmul-asic-day1
git init -b main
bash scripts/capture_tool_versions.sh
```

The script only queries tools already on your `PATH`; it does not install, update, or modify the EDA tools.

## Technology and toolchain

The project will use the existing local EDA installation and PDK. No tool or PDK installation is required as part of this repository. See [`docs/technology_config.md`](docs/technology_config.md) and [`docs/tool_versions.txt`](docs/tool_versions.txt).

To capture the versions from the machine that runs the flow:

```bash
bash scripts/capture_tool_versions.sh
```

This writes the detected versions and environment variables to `docs/tool_versions.txt`. It must be run on the user's EDA workstation or WSL environment; version values are intentionally not fabricated in this scaffold.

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

- [x] Initial project objective and scope recorded
- [x] Initial matrix/data-format/clock assumptions recorded
- [x] Proposed top-level interface documented
- [x] SKY130HD technology platform recorded
- [x] Repository skeleton created
- [ ] Actual local tool versions captured by running `scripts/capture_tool_versions.sh`
- [ ] Exact Liberty file and PVT timing corner recorded from the existing flow configuration

## Measurement policy

Keep the original baseline configuration and raw reports. Change one major variable at a time in controlled experiments. Record the tool, platform, library, corner, constraints, and configuration for every QoR result. Do not put estimated values in the measured-results tables.

## Next milestone

Day 2: define the microarchitecture, including MAC parallelism, accumulator sizing, data movement, control FSM, and pipeline strategy. Update the interface contract if the architecture review requires it, then freeze the RTL specification before coding.
