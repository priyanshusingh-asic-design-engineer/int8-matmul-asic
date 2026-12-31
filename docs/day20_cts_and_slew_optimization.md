# Day 20: Clock Tree Synthesis, Timing Repair and Slew Optimization

## 1. Objective

Complete post-placement Clock Tree Synthesis (CTS), repair hold and setup
violations, optimize signal slew, and generate a validated post-CTS checkpoint
for the INT8 matrix-multiplication accelerator.

Technology: SKY130HD
Clock: core_clk
Target clock period: 10 ns (100 MHz)
Tool: OpenROAD 26Q4
Flow: OpenROAD-flow-scripts

## 2. Starting checkpoint

The starting placement checkpoint was the frozen Day 16D detailed placement
selected during Day 19:

- results/placement/day16_setup_repaired_detailed_place.odb
- results/placement/day16_setup_repaired_detailed_place.def

The starting checkpoint is tracked in the previous Git commit.

## 3. Clock Tree Synthesis

CTS was performed using the SKY130HD dedicated clock buffer cells:

- sky130_fd_sc_hd__clkbuf_1
- sky130_fd_sc_hd__clkbuf_2
- sky130_fd_sc_hd__clkbuf_4
- sky130_fd_sc_hd__clkbuf_8
- sky130_fd_sc_hd__clkbuf_16

The CTS flow created 314 clock buffers, including 277 leaf buffers.
The original 2,376 clock sinks were expanded to 2,625 sinks after CTS.
The maximum clock tree level was 5.

The raw CTS checkpoint was:

- results/cts/day20_cts_raw.odb
- results/cts/day20_cts_raw.def

## 4. Hold repair

The raw CTS checkpoint initially had significant hold violations.

Initial estimated post-CTS timing:
- Hold WNS: approximately -0.643 ns
- Hold TNS: approximately -160.666 ns

Hold repair inserted 28 delay buffers
(sky130_fd_sc_hd__dlygate4sd3_1).

After hold repair:
- Hold WNS: approximately +0.067 ns
- Hold TNS: 0 ns
- Setup WNS: approximately -0.04 ns
- Setup TNS: approximately -0.11 ns

The hold-repaired checkpoint was independently checked with the propagated
clock enabled.

## 5. Setup repair

Setup repair resized six instances.

After setup repair:
- Setup WNS: approximately +0.01 ns
- Setup TNS: 0 ns
- Hold WNS: approximately +0.06 ns
- Hold TNS: 0 ns

The setup-repaired checkpoint became the input for subsequent slew
optimization.

## 6. Slew diagnosis and optimization

The initial detailed electrical analysis identified four distinct signal
nets with maximum-slew violations.

Experiment A selectively upsized available driver cells:

- o32ai_1 to o32ai_2
- o21ai_0 to o21ai_2
- a21oi_1 to a21oi_2
- and2_0 to and2_2
- o211ai_1 to o211ai_2

Experiment A retained positive setup and hold slack.

Four subsequent experiments inserted one local
sky130_fd_sc_hd__buf_2 buffer at a time:

| Experiment | Target net | Load pin | Purpose |
|---|---|---|---|
| B | _29771_ | wire17691/A | Reduce slew |
| C | _29650_ | wire17876/A | Reduce slew |
| D | _29800_ | _66660_/A2 | Reduce slew |
| E | _29904_ | wire17521/A | Reduce slew |

Each experiment loaded the previous experiment's checkpoint.
The final Experiment E checkpoint therefore contains the selective upsizing
from A and all four local buffers.

## 7. Final Experiment E results

Final checkpoint:
- results/cts/day20_cts_slew_buffer_E.odb
- results/cts/day20_cts_slew_buffer_E.def

Estimated placement-based timing:

- Setup WNS: +0.0047 ns (+4.7 ps)
- Setup TNS: 0 ns
- Hold WNS: +0.0562 ns (+56.2 ps)
- Hold TNS: 0 ns

Clock skew:
- Setup skew: +0.2994 ns
- Hold skew: -0.1556 ns

Physical and electrical checks:
- Maximum-slew violations: 0
- Maximum-fanout violations: 0
- Maximum-capacitance violations: 0
- Placement legality: passed
- Design area: 383,469 um^2
- Utilization: approximately 52%

The final electrical report contained no violating entries.

## 8. Independent validation

Experiment E was independently reloaded from its saved ODB.

The validation restored:
- SKY130HD LEF and Liberty
- Project SDC
- SKY130HD RC configuration
- Signal and clock routing layer settings
- Propagated core_clk

Placement parasitics were estimated before timing and electrical checks.

Independent validation reproduced:
- Zero setup TNS
- Zero hold TNS
- No reported slew violations
- No reported fanout violations
- No reported capacitance violations
- No placement legality violations
- Design area of 383,469 um^2

The final ODB and DEF passed SHA-256 verification using:

reports/cts/day20_slew_E_checkpoint.sha256

## 9. Important limitations

These results are based on placement-estimated parasitics. They are not
routed or extraction-based signoff results.

The setup margin is very small (+4.7 ps). Global routing, detailed routing,
DRC checking, parasitic extraction, and post-route STA are still required.

Experiment E is the selected Day 20 pre-route checkpoint and should not be
overwritten.

## 10. Day 20 flow scripts

Main flow:
- flow/day20_cts.tcl
- flow/day20_hold_repair.tcl
- flow/day20_setup_repair.tcl
- flow/day20_final_validation.tcl

Slew optimization and diagnostics:
- flow/day20_slew_net_debug.tcl
- flow/day20_slew_upsizing_A.tcl
- flow/day20_slew_buffer_B.tcl
- flow/day20_slew_buffer_C.tcl
- flow/day20_slew_buffer_D.tcl
- flow/day20_slew_buffer_E.tcl

Independent validation:
- flow/day20_slew_B_validation.tcl
- flow/day20_slew_C_validation.tcl
- flow/day20_slew_D_validation.tcl
- flow/day20_slew_E_validation.tcl

## 11. Day 20 completion status

CTS, hold repair, setup repair, slew optimization, and independent
placement-based validation are complete.

Selected checkpoint:
results/cts/day20_cts_slew_buffer_E.odb
results/cts/day20_cts_slew_buffer_E.def

Next milestone: global routing and congestion analysis.
