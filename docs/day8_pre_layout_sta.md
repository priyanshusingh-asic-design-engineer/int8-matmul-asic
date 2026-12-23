# Day 8 – Pre-layout Static Timing Analysis

## 1. Objective

Perform initial pre-layout static timing analysis (STA) of the
synthesized INT8 matrix multiplication accelerator using OpenROAD
and the SKY130HD standard-cell library.

The objectives are:
- Evaluate setup and hold timing.
- Identify the critical timing path.
- Analyze high-fanout nets.
- Check maximum transition, capacitance and fanout violations.
- Establish a pre-layout timing baseline for future optimization.

## 2. Technology and Constraints

Technology: SKY130HD
Library corner: TT, 25°C, 1.8 V
Target clock period: 10 ns
Target frequency: 100 MHz

Timing constraints:
- Setup clock uncertainty: 0.200 ns
- Hold clock uncertainty: 0.050 ns
- Maximum input delay: 1.000 ns
- Minimum input delay: 0.100 ns
- Maximum output delay: 1.000 ns
- Minimum output delay: 0.100 ns
- Maximum fanout: 16
- Maximum transition: 0.500 ns

These are initial project constraints and assumptions, not signoff
constraints.

## 3. Setup Timing Results

| Metric | Result |
|---|---:|
| Worst setup slack | -61.86 ns |
| WNS | -61.86 ns |
| TNS | -105717.81 ns |
| Worst path arrival time | 71.36 ns |
| Worst path required time | 9.50 ns |

The design has significant negative setup slack.

### Critical Path

Startpoint: State control flip-flop
Endpoint: PE accumulator flip-flop
Endpoint signal: u_mac_array.gen_row[3].gen_col[5].u_mac_pe.acc_out[13]

The critical path is a control-to-accumulator path. The path includes
high-fanout control logic and multiple combinational gates.

The critical delay is strongly affected by excessive fanout and
large capacitive loading.

## 4. Hold Timing Results

| Metric | Result |
|---|---:|
| Worst hold slack | +0.16 ns |
| Hold WNS | 0.00 ns |
| Hold TNS | 0.00 ns |

The worst reported hold path has positive slack. Full hold closure
will be evaluated again after physical implementation and routing.

## 5. Clock Information

| Metric | Result |
|---|---:|
| Minimum clock period reported by OpenROAD | 71.86 ns |
| Corresponding reported frequency | 13.92 MHz |

This is an early pre-layout estimate. It must not be treated as
the final achievable operating frequency because physical
placement, buffering, clock-tree synthesis, routing and parasitic
extraction have not been performed.

## 6. High-Fanout Analysis

The state control net has approximately 2270 connected load pins
according to the report_net output.

Observed characteristics:
- State net slew: 43.89 ns
- State net capacitance: approximately 4.78 pF
- Maximum fanout constraint: 16
- Maximum capacitance constraint: 0.16 pF

Other high-fanout nets were also observed, including a net with
approximately 1124 loads.

These results indicate substantial fanout and electrical
constraint violations.

## 7. Design Rule Violations

The initial STA analysis reports violations related to:
- Maximum fanout
- Maximum capacitance
- Maximum transition

These violations are recorded in:

reports/timing/day8_design_rule_violations.rpt

They are not yet physically repaired.

## 8. Hold and Setup Path Reports

Detailed setup paths:

reports/timing/day8_setup_paths.rpt

Detailed hold paths:

reports/timing/day8_hold_paths.rpt

Timing metrics:

reports/timing/day8_timing_metrics.log

## 9. Key Observations

1. The synthesized design does not meet the initial 10 ns clock
   target.
2. The worst setup path is a control-to-accumulator path.
3. Excessive fanout on control signals contributes significantly
   to delay and electrical violations.
4. The worst reported hold path has positive slack.
5. Physical optimization, buffering, placement and routing are
   required before making meaningful final PPA conclusions.

## 10. Conclusion

Day 8 established the pre-layout STA baseline for the INT8 matrix
multiplication accelerator using SKY130HD.

The main issue identified is severe setup timing degradation
associated with high-fanout control logic.

The setup, hold and electrical-constraint reports will be used
as references during subsequent physical implementation and
timing optimization stages.
