# Day 8 — Pre-Layout Static Timing Analysis

## 1. Objective

Run pre-layout static timing analysis (STA) on the synthesized, SKY130HD-mapped INT8 matrix-multiply accelerator. The purpose is to establish a timing baseline, identify the worst setup path, inspect hold paths and transition violations, and relate the critical logic cone to the RTL.

This is a **pre-layout** analysis. No placement, clock-tree synthesis (CTS), routed interconnect, or extracted physical parasitics are included. These results are therefore useful for identifying logical timing risks, but they are not post-route timing results and do not demonstrate timing closure.

## 2. Design and tool setup

| Item | Configuration |
|---|---|
| Top module | `int8_matmul_accelerator` |
| Technology/library | SKY130HD, `sky130_fd_sc_hd__tt_025C_1v80.lib` |
| Library corner | Typical, 25 °C, 1.8 V (`tt_025C_1v80`) |
| Synthesis tool | Yosys 0.52 |
| STA tool | OpenSTA 2.0.17 |
| Clock | `core_clk` |
| Clock period | 10.0 ns (100 MHz target) |
| Clock waveform | 0.0 ns rising edge, 5.0 ns falling edge |

The mapped synthesis netlist was exported to an OpenSTA-compatible Verilog form using Yosys `write_verilog -noattr -noexpr -simple-lhs`. This export rewrites the Verilog representation for parser compatibility; it does not represent a new synthesis or remapping stage.

## 3. Timing constraints used

The analysis used `constraints/int8_matmul_accelerator.sdc` with the following principal constraints:

| Constraint | Value |
|---|---:|
| Clock period | 10.0 ns |
| Setup clock uncertainty | 0.20 ns |
| Hold clock uncertainty | 0.05 ns |
| Input delay max / min | 2.0 ns / 0.2 ns |
| Output delay max / min | 2.0 ns / 0.2 ns |
| Configured max transition | 0.5 ns |

The I/O delays and max-transition value are preliminary project constraints. They should be treated as assumptions until confirmed against interface requirements and the applicable library/design methodology. In particular, the max-transition violations reported below are violations against the configured 0.5 ns SDC limit.

## 4. Setup timing results

The worst setup slack (WNS) and total negative slack (TNS) reported by OpenSTA were:

| Metric | Result |
|---|---:|
| Worst negative slack (WNS) | **−9.493 ns** |
| Total negative slack (TNS) | **−938.802 ns** |

The five worst setup paths were:

| Rank | Startpoint | Endpoint | Slack |
|---:|---|---|---:|
| 1 | `u_controller.k_idx[0]` | MAC lane 0 `product_pipe[15]` | −9.493 ns |
| 2 | `u_controller.k_idx[0]` | MAC lane 7 `product_pipe[15]` | −9.491 ns |
| 3 | `u_controller.k_idx[0]` | MAC lane 3 `product_pipe[15]` | −9.490 ns |
| 4 | `u_controller.k_idx[0]` | another lane's `product_pipe[15]` | −9.398 ns |
| 5 | `u_controller.k_idx[0]` | another lane's `product_pipe[15]` | −9.387 ns |

For the worst path, the reported data arrival time was 19.195 ns and the required time was 9.702 ns, resulting in −9.493 ns slack. The path begins at the controller's `k_idx[0]` register and ends at the most-significant bit of the product pipeline register in MAC lane 0.

The worst path contains approximately 24 combinational logic stages/gates in the reported mapped path. It passes through mux and compound-gate logic before reaching the product pipeline endpoint. The NOR4B instance `_06247_` (`sky130_fd_sc_hd__nor4b_1`) is a notable stage: its reported incremental delay is 7.379 ns under the path's actual input slew and output load. This is a path-specific delay contribution, not the isolated intrinsic delay of the cell.

## 5. Fanout, capacitance, and transition observations

Two heavily loaded signals were identified in the critical logic cone:

| Signal | Fanout | Capacitance | Reported transition |
|---|---:|---:|---:|
| `u_controller.k_idx[0]` | 126 | 0.715 pF | 6.575 ns at launch |
| NOR4B output net `_01197_` | 96 | 0.242 pF | 9.636 ns |

The NOR4B output's reported transition of 9.636 ns exceeds the configured 0.5 ns maximum-transition constraint by 9.136 ns. A text search for `VIOLATED` in `reports/day8/max_transition_violations.rpt` returned 8,048 pin-level violation entries. This is a count of report entries, not a count of unique violating nets.

The high fanout and capacitance indicate that net loading is an important contributor to the poor slew and delay in this pre-layout timing model. Physical buffering and placement may change these values; they must be re-evaluated after implementation.

## 6. Critical-cone investigation and RTL correlation

A backward driver trace of the NOR4B output `_01197_` identified the following structure:

- `_06247_` is a `sky130_fd_sc_hd__nor4b_1` cell driving `_01197_`.
- Its input cones include `nor2_1`, `a21oi_1`, `o22ai_1`, and `nor3_1` cells.
- The traced cones contain MUX4 cells selecting stored A-matrix bits, including entries such as `a_mem[58][7]` through `a_mem[63][7]` and other groups of A-memory entries.
- The MUX4 select pins are driven by `u_controller.k_idx[0]` and `u_controller.k_idx[2]`; additional logic uses `k_idx[1]`.
- Row-decoding logic also uses `u_controller.row_idx[2:0]`.
- The identified A-memory data bits are driven by enabled flip-flop cells (`sky130_fd_sc_hd__edfxtp_1`).

This is consistent with the RTL's dynamically indexed A-memory read:

```systemverilog
assign a_operand = a_mem[{row_idx, k_idx}];
```

The index combines the three-bit row index and three-bit K index to select one of 64 stored bytes. The mapped implementation therefore contains read-selection and row-decoding logic between the controller registers and the datapath.

The worst path ends at `product_pipe[15]`, so the reported path includes operand-selection logic and continues through combinational datapath logic to the product pipeline register. The trace supports identifying the A-memory selection network and address-control loading as important optimization targets. It does **not**, by itself, quantify the fraction of total path delay due to the A-memory mux network versus the multiplier. A detailed cell-by-cell timing breakdown is needed before assigning all of the delay to one block.

The backward Python trace was bounded by a maximum depth of five and therefore is not a complete enumeration of every branch of the logic cone. It is used here as a structural diagnostic, not as a substitute for the STA path report.

## 7. Hold timing observations

The five worst hold paths shown in the generated report had positive slack:

| Startpoint | Endpoint | Hold slack |
|---|---|---:|
| `rst_n` | `_13094_` | +0.249 ns |
| `wr_data[0]` | `_11203_` | +0.252 ns |
| `wr_data[1]` | `_11204_` | +0.252 ns |
| `wr_data[2]` | `_11205_` | +0.252 ns |
| `wr_data[3]` | `_11206_` | +0.252 ns |

These five reported paths have positive slack. This observation should not be generalized to every hold path without reviewing a complete all-path or all-violator hold report.

## 8. Synthesis-area context

The Day 7 mapped Yosys synthesis report recorded a total mapped cell area of **120,426.7488 Liberty area units**. The report counted 2,684 mapped sequential cell instances: 2,240 enabled flip-flops and 444 ordinary flip-flops. The enabled flip-flop count corresponds to the 2,240 register bits used by the A, B, and C register-based memories.

This is a synthesis-level area estimate. It is not placed core area or routed area, and the area unit should not be labeled as µm² unless the library area-unit interpretation has been independently confirmed.

## 9. Main findings

1. The 10 ns target is not met in the synthesized pre-layout timing analysis: WNS is −9.493 ns and TNS is −938.802 ns.
2. The worst reported path starts at `u_controller.k_idx[0]` and ends at MAC lane 0 `product_pipe[15]`.
3. The path's logic cone includes dynamic A-memory read-selection and row-decoding logic, followed by datapath logic leading to the product pipeline register.
4. `k_idx[0]` and the NOR4B output net have high fanout and significant capacitive loading, with very poor reported transition values.
5. The worst five displayed hold paths have positive slack; this does not prove that all hold paths pass.
6. The max-transition report contains 8,048 pin-level violation entries against the preliminary 0.5 ns SDC limit.

## 10. Limitations and next steps

This analysis uses a synthesized mapped netlist without placement, CTS, routed interconnect, or extracted parasitics. It is a logical/pre-layout timing baseline only. It does not demonstrate timing closure or physical signoff.

Recommended next steps:

1. Preserve this netlist, SDC, timing reports, synthesis reports, and RTL as the baseline revision.
2. Inspect the complete cell-by-cell setup path to separate A-memory selection delay from multiplier delay.
3. Evaluate an A-row-prefetch architecture as a separate experimental branch. The proposed approach is to load the eight elements of the current A row into a local row buffer before the row's MAC operations, then select among those eight values using `k_idx`.
4. Re-run functional verification, lint, synthesis, and pre-layout STA using the same library and SDC constraints.
5. Compare timing, area, sequential-cell count, and cycle count with the baseline. Reassess the design after placement and parasitic extraction when a physical implementation flow is available.

## 11. Generated Day 8 artifacts

The following files were generated during the Day 8 pre-layout STA work:

- `scripts/day8/prelayout_sta.tcl`
- `reports/day8/prelayout_sta.log`
- `reports/day8/setup_paths.rpt`
- `reports/day8/hold_paths.rpt`
- `reports/day8/worst_slack.rpt`
- `reports/day8/wns.rpt`
- `reports/day8/tns.rpt`
- `reports/day8/max_transition_violations.rpt`
- `reports/day8/sta_netlist_export.log`
- `results/day8/int8_matmul_accelerator_sta.v`

The STA-compatible netlist and report files should be retained with the baseline so that the analysis can be reproduced and compared against later architectural experiments.
