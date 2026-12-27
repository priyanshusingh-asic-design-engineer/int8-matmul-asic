# Day 16: Timing and Electrical Optimization

## 1. Objective

Perform timing-driven placement and physical design-rule repair
of the INT8 matrix multiplication accelerator using OpenROAD
and the SKY130HD platform.

The experiments investigate:
- Timing-driven global placement
- High-fanout control-net repair
- Maximum transition and capacitance repair
- Long-wire buffering
- Setup timing repair

## 2. Technology and constraints

- Platform: SKY130HD
- Clock: core_clk
- Clock period: 10 ns
- Target frequency: 100 MHz
- Setup uncertainty: 0.2 ns
- Hold uncertainty: 0.05 ns
- Maximum fanout: 16
- Maximum transition: 0.5 ns

All timing results in this document use placement-based
parasitic estimation and ideal clock assumptions.

## 3. Day 16A: Timing-driven placement

Starting database:
results/placement/day15_rc_after_pdn.odb

Configuration:
- Density: 0.60
- Random seed: 1
- Timing-driven placement: enabled
- Maximum timing-driven net weight: 5.0
- Reweighted net percentage: 10%
- Overflow thresholds: 64 and 20

Results:
- Global placement iterations: 491
- Final overflow: 0.0985
- Global placement HPWL: 863613.04 um
- Legalized HPWL: 941741.2 um
- Design area: 308762 um2
- Utilization: approximately 42%
- Setup WNS: -152.00 ns
- Setup TNS: -243686.02 ns
- Hold WNS: +0.30 ns
- Hold TNS: 0 ns

Timing-driven placement alone did not resolve the
electrical loading problem.

## 4. Electrical violation investigation

Initial electrical violation report:

- Maximum slew violations: 52140
- Maximum fanout violations: 400
- Maximum capacitance violations: 550

Major initial offenders:
- FSM state output: 2269 loads, 8.11 pF
- Synthesized control net: 1124 loads, 4.78 pF

The state signal controls MAC enable and other controller
functions across the 64 processing elements.

## 5. Day 16B: Physical electrical repair

Starting database:
results/placement/day16_timing_driven_detailed_place.odb

Command:
repair_design -max_utilization 60

Results:
- Resized instances: 2650
- Inserted buffers: 3692
- Repaired nets: 1494
- Final slew violations: 363
- Final fanout violations: 0
- Final capacitance violations: 0
- Setup WNS: -0.94 ns
- Setup TNS: -22.74 ns
- Hold WNS: +0.22 ns
- Hold TNS: 0 ns
- Design area: 343294 um2
- Utilization: 46.4%

## 6. Day 16C: Long-wire repair

Starting database:
results/placement/day16_repaired_detailed_place.odb

Configuration:
- Maximum wire length: 200 um
- Maximum utilization: 60%

Results:
- Long wires reported by repair engine: 1596
- Resized instances: 10
- Inserted buffers: 3175
- Final slew violations: 31
- Final fanout violations: 0
- Final capacitance violations: 0
- Setup WNS: -1.34 ns
- Setup TNS: -25.43 ns
- Hold WNS: +0.36 ns
- Hold TNS: 0 ns
- Design area: 372028 um2
- Utilization: 50.3%

This experiment significantly reduced the remaining slew
violations, at the cost of additional area.

## 7. Day 16D: Setup timing repair

Starting database:
results/placement/day16_wire_repaired_detailed_place.odb

Command:
repair_timing -setup -max_utilization 60

Results:
- Instances resized upward: 37
- Buffers inserted: 1
- Buffers removed: 1
- Pin swaps: 3
- Final slew violations: 31
- Final fanout violations: 0
- Final capacitance violations: 0
- Setup WNS: +0.03 ns
- Setup TNS: 0 ns
- Hold WNS: +0.36 ns
- Hold TNS: 0 ns
- Design area: 372246 um2
- Utilization: 50.3%

Detailed placement converged with zero illegal cells and
zero illegal sites.

## 8. Experiment comparison

| Metric | Day 16B | Day 16C | Day 16D |
|---|---:|---:|---:|
| Setup WNS (ns) | -0.94 | -1.34 | +0.03 |
| Setup TNS (ns) | -22.74 | -25.43 | 0 |
| Hold WNS (ns) | +0.22 | +0.36 | +0.36 |
| Slew violations | 363 | 31 | 31 |
| Fanout violations | 0 | 0 | 0 |
| Capacitance violations | 0 | 0 | 0 |
| Area (um2) | 343294 | 372028 | 372246 |
| Utilization (%) | 46.4 | 50.3 | 50.3 |

## 9. Selected checkpoint

Day 16D is selected as the preferred preliminary
placement checkpoint because it achieves positive setup
slack while retaining the electrical improvements from
Day 16C.

Day 16B and Day 16C are retained as alternative
optimization checkpoints for comparison.

## 10. Limitations

- The 31 remaining slew violations are unresolved.
- The setup margin is only 0.03 ns.
- Parasitics are placement estimates, not extracted
  routed parasitics.
- The clock is still treated as ideal.
- CTS, detailed routing, extraction and signoff checks
  have not yet been completed.

Therefore, positive placement-based WNS does not
establish final timing closure.
