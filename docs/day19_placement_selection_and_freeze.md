# Day 19 — Placement Selection and Freeze

## 1. Project

Design: 8x8 signed INT8 Matrix Multiplication Accelerator
Platform: SKY130HD
Target clock: 10 ns (100 MHz)
Flow: Yosys / OpenROAD / OpenSTA
Stage: Post-placement, pre-CTS

## 2. Selected placement checkpoint

Selected candidate: Day16D — setup-repaired detailed placement.

ODB:
results/placement/day16_setup_repaired_detailed_place.odb

DEF:
results/placement/day16_setup_repaired_detailed_place.def

Day16D is retained as the primary pre-CTS implementation.
The original checkpoint is not modified.

## 3. Final placement measurements

Measurement basis:
- SKY130HD typical Liberty library
- Project SDC constraints
- Official SKY130HD setRC.tcl
- Signal routing layers met1-met5
- Clock routing layers met3-met5
- estimate_parasitics -placement

| Metric | Day16D result |
|---|---:|
| Design area | 372,246 um^2 |
| Placement utilization | 50.3% |
| Setup WNS | +0.03 ns |
| Setup TNS | 0.00 ns |
| Hold WNS | +0.36 ns |
| Hold TNS | 0.00 ns |
| Maximum slew violations | 31 pin entries |
| Worst reported slew | 0.54 ns |
| Maximum slew limit | 0.50 ns |
| Maximum fanout violations | 0 |
| Maximum capacitance violations | 0 |

Placement legality evidence:
The Day16D detailed-placement legalizer converged after seven
iterations, with zero remaining illegal cells and illegal sites.

The Day19 baseline electrical measurement is archived at:
reports/placement/day19_day16d_electrical_baseline.log

## 4. Candidate comparison and selection rationale

### Day16D
- Positive setup slack.
- Zero setup and hold TNS.
- Only 31 reported slew-violating pin entries.
- Worst reported slew is 0.54 ns.
- Selected as the primary pre-CTS checkpoint.

### Day17 Candidate B — 60% density
- Setup WNS: -0.27 ns.
- Setup TNS: -1.20 ns.
- Slew violations: 2,509.
- Worst slew: 2.13 ns.
- Better global-routing congestion than Day16D, but substantially
  worse timing and electrical results.
- Rejected as the primary checkpoint.

### Day18 Candidate C — 57% density
- Setup WNS: -0.51 ns.
- Setup TNS: -2.66 ns.
- Slew violations: 2,680.
- Worst slew: 2.14 ns.
- Rejected.

### Day19 Candidate D — protected delay-cell placement
- 49 delay cells and 48 unique direct drivers identified.
- 89 instances protected.
- Protection verified after global and detailed placement.
- Setup WNS: -0.17 ns.
- Setup TNS: -0.77 ns.
- Slew violations: 2,512.
- Worst slew: 1.52 ns.
- Rejected as the primary checkpoint.

## 5. Known placement and routability risk

The Day16D global-routing experiment reported:
- CUGR congestion: 77.92
- Maximum edge overflow: 2.19
- Wire overflow: 57.14
- Via overflow: 20.77

Candidate B demonstrated substantially better estimated global-routing
congestion. However, its timing and electrical regressions make it
less suitable as the primary checkpoint at this stage.

Day16D's remaining 31 slew violations must also be addressed or
re-evaluated during subsequent optimization.

Global-routing congestion figures are estimates. They are not
detailed-routing DRC results or signoff results.

## 6. Freeze decision

Decision: FREEZE DAY16D.

The Day16D ODB and DEF remain the authoritative Day19
pre-CTS placement checkpoint.

The SHA-256 fingerprints are recorded in:
reports/placement/day19_frozen_checkpoint.sha256

Do not overwrite the selected ODB or DEF.
All subsequent operations must read this checkpoint and
write their outputs to new Day20 result files.

## 7. Handoff to Day20 — Clock Tree Synthesis

Starting placement database:
results/placement/day16_setup_repaired_detailed_place.odb

Starting constraints:
constraints/int8_matmul_accel.sdc

Technology:
SKY130HD

Before CTS:
- Load the same technology LEF and Liberty files.
- Load the project SDC.
- Load the official SKY130HD RC configuration.
- Preserve the selected Day16D database.
- Save CTS results to separate Day20 output files.

After CTS, evaluate:
- Clock insertion delay
- Clock skew
- Clock transition
- Setup WNS and TNS
- Hold WNS and TNS
- Electrical violations
- Clock-tree cell count and area

Day19 completion does not imply CTS or routing signoff.
The design still requires clock-tree synthesis, routing,
post-route parasitic extraction, timing closure and physical verification.
