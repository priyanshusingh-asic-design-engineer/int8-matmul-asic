# Day 9 – Baseline Freeze

## 1. Project Information

Project:
RTL-to-GDSII Physical Design and PPA Optimization of an
INT8 Matrix-Multiply Accelerator

Target:
NVIDIA Physical Design interview preparation

Technology:
SkyWater SKY130HD

Flow:
SystemVerilog -> Yosys -> OpenROAD -> Timing Analysis

Baseline checkpoint:
Pre-floorplan, post-synthesis, pre-layout STA.

## 2. Design Architecture

- Matrix dimensions: 8 x 8
- Input data type: Signed INT8
- Processing elements: 64 MAC PEs
- MAC operation: 8-bit signed multiplication and accumulation
- Accumulator width: 19 bits
- Architecture: Output-stationary
- Computation: 8 MAC operations per PE
- Controller: IDLE and COMPUTE states

The accelerator computes:

C[i][j] = sum(A[i][k] * B[k][j]), k = 0 to 7

## 3. Baseline Git Checkpoints

| Stage | Commit |
|---|---|
| Day 7 SKY130HD synthesis baseline | e83274b |
| Day 8 pre-layout STA | 5036d47 |

The Day 8 commit is synchronized with origin/main.

The Day 8 commit preserves the timing analysis scripts,
reports, and documentation.

## 4. Toolchain and Technology

| Tool / Component | Version / Configuration |
|---|---|
| OpenROAD | 26Q4-3723-ge545fa7c8a |
| Yosys | 0.68+post |
| Platform | SKY130HD |
| Liberty corner | TT, 25°C, 1.8 V |
| Operating environment | Docker on Ubuntu |
| RTL language | SystemVerilog |

The SKY130HD platform files are supplied by the
OpenROAD-flow-scripts Docker environment.

## 5. Synthesis Baseline

Source report:
reports/synthesis/day7_sky130hd_stat.rpt

Mapped netlist:
results/synthesis/int8_matmul_accel_sky130hd.v

| Metric | Baseline |
|---|---:|
| Standard-cell instances | 36,543 |
| Flip-flops | 2,376 |
| Total mapped cell area | 296428.048 |
| Sequential area | 47,565.6192 |
| Combinational area | 248,862.429 |
| Sequential area percentage | 16.05% |
| Combinational area percentage | 83.95% |

Area values are reported in the library's area units.

The mapped netlist passed an independent Yosys
connectivity check with zero reported problems.

## 6. Timing Constraints

Source:
constraints/int8_matmul_accel.sdc

| Constraint | Value |
|---|---:|
| Clock period | 10.000 ns |
| Target frequency | 100 MHz |
| Setup uncertainty | 0.200 ns |
| Hold uncertainty | 0.050 ns |
| Maximum input delay | 1.000 ns |
| Minimum input delay | 0.100 ns |
| Maximum output delay | 1.000 ns |
| Minimum output delay | 0.100 ns |
| Maximum fanout | 16 |
| Maximum transition | 0.500 ns |

These are initial project constraints, not signoff constraints.

## 7. Pre-layout STA Baseline

Source:
reports/timing/day8_timing_metrics.log

### Setup timing

| Metric | Result |
|---|---:|
| Worst setup slack | -61.86 ns |
| WNS | -61.86 ns |
| TNS | -105717.81 ns |
| Worst path arrival | 71.36 ns |
| Worst path required | 9.50 ns |

### Hold timing

| Metric | Result |
|---|---:|
| Worst hold slack | +0.16 ns |
| Hold WNS | 0.00 ns |
| Hold TNS | 0.00 ns |

### Clock information

| Metric | Result |
|---|---:|
| Minimum clock period reported | 71.86 ns |
| Corresponding reported frequency | 13.92 MHz |

The reported minimum period and frequency are pre-layout estimates.
They are not physically validated operating limits.

## 8. Critical Path Baseline

Startpoint:
State control flip-flop.

Endpoint:
PE accumulator flip-flop.

Endpoint signal:
u_mac_array.gen_row[3].gen_col[5].u_mac_pe.acc_out[13]

The critical path is a control-to-accumulator path.

The analysis identified high-fanout control logic and
large capacitive loading as major contributors to the
poor pre-layout timing result.

## 9. High-Fanout Baseline

Observed state net characteristics:

| Metric | Result |
|---|---:|
| Connected load pins | Approximately 2,270 |
| Net slew | 43.89 ns |
| Net capacitance | Approximately 4.78 pF |
| Maximum fanout constraint | 16 |
| Maximum capacitance constraint | 0.16 pF |

Another high-fanout net had approximately 1,124 loads.

These violations are not physically repaired at this stage.

## 10. Preserved Reports

### Synthesis

- reports/synthesis/day7_sky130hd.log
- reports/synthesis/day7_sky130hd_stat.rpt
- reports/synthesis/day7_generic_stat.rpt
- results/synthesis/int8_matmul_accel_sky130hd.v

### Timing

- reports/timing/day8_setup_paths.rpt
- reports/timing/day8_hold_paths.rpt
- reports/timing/day8_design_rule_violations.rpt
- reports/timing/day8_timing_metrics.log

### Flow scripts

- flow/day8_pre_layout_sta.tcl
- flow/day8_fanout_debug.tcl
- flow/day8_timing_metrics.tcl

## 11. Baseline Limitations

1. Timing analysis is pre-layout.
2. No placement-based parasitics are available.
3. Clock-tree synthesis has not been performed.
4. Detailed routing and parasitic extraction have not been performed.
5. Physical setup and hold closure have not been demonstrated.
6. The 13.92 MHz estimate must not be treated as final silicon performance.

## 12. Rules for Future Experiments

1. Preserve the original RTL and mapped synthesis baseline.
2. Do not overwrite baseline reports.
3. Change one major experiment variable at a time.
4. Record all configuration parameters.
5. Save raw reports and logs for every experiment.
6. Compare each result against this frozen baseline.
7. Never claim an improvement without measured evidence.

## 13. Naming Convention

Use:

dayNN_stage_sky130hd_experiment_artifact.ext

Examples:

day10_floorplan_sky130hd_baseline_config.tcl
day11_floorplan_sky130hd_low_utilization.rpt
day15_placement_sky130hd_baseline.rpt
day20_cts_sky130hd_baseline.rpt
day27_timing_sky130hd_postroute_summary.rpt

## 14. Conclusion

Days 1–8 established the RTL, functional verification,
SKY130HD synthesis baseline, timing constraints and
pre-layout STA methodology.

This document freezes the measured pre-floorplan baseline.

All future floorplanning, placement, clock-tree synthesis,
routing and timing-closure experiments should be compared
against the preserved results documented here.
