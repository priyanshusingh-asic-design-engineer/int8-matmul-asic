# Day 18: Placement Density Optimization

## 1. Objective

Study the effect of reducing global-placement target density
from 60% to 57% for the 8x8 INT8 matrix multiplication accelerator.

The experiment changes only one major parameter: target density.

## 2. Experimental methodology

Common configuration:
- Platform: SKY130HD
- Input database: Day16D setup-repaired placement
- Timing-driven placement: Enabled
- Routability-driven placement: Enabled
- Congestion estimator: RUDY
- Random seed: 1
- Signal layers: met1-met5
- Clock layers: met3-met5
- Official SKY130HD RC configuration
- CUGR iterations: 10
- Effective global-routing adjustment: 0.1

Candidate B: 60% density (Day17 baseline)
Candidate C: 57% density (Day18 experiment)

Both candidates were independently placed from the same
Day16D checkpoint and evaluated using identical CUGR settings.

## 3. Placement results

| Metric | Candidate B: 60% | Candidate C: 57% |
|---|---:|---:|
| Global placement iterations | 1472 | 1481 |
| Routability iterations | 1065 | 1073 |
| Final overflow | 0.0990 | 0.0992 |
| Weighted congestion | 0.9841 | 0.9897 |
| Artificial inflation | 9.43% | 7.93% |
| Global placement HPWL (um) | 1470164.01 | 1500624.03 |
| Legalized HPWL (um) | 1547662.5 | 1574214.1 |
| Post-DPL setup WNS (ns) | -0.27 | -0.51 |
| Post-DPL setup TNS (ns) | -1.20 | -2.66 |
| Hold WNS (ns) | +0.36 | +0.38 |
| Hold TNS (ns) | 0.00 | 0.00 |

Both candidates reached zero illegal cells and zero illegal sites
after detailed placement.

Actual detailed-placement utilization was 50.3% for both.

Artificial inflation is a placer optimization metric and must
not be interpreted as actual standard-cell area.

## 4. Global-routing results

| Metric | Candidate B: 60% | Candidate C: 57% |
|---|---:|---:|
| Total congestion | 14.45 | 14.82 |
| Maximum edge overflow | 0.41 | 0.41 |
| Wire overflow | 0.00 | 0.00 |
| Via overflow | 14.45 | 14.82 |
| Global-route wire length (um) | 2323857 | 2348622 |
| Total via count | 209927 | 209385 |
| Setup WNS (ns) | -0.25 | -0.51 |
| Setup TNS (ns) | -1.80 | -3.14 |
| Hold WNS (ns) | +0.36 | +0.37 |
| Hold TNS (ns) | 0.00 | 0.00 |

## 5. Analysis

Reducing target density from 60% to 57% produced:

- 2.56% higher total congestion.
- 1.07% higher global-route wire length.
- 260 ps worse setup WNS.
- 1.34 ns worse setup TNS.
- 542 fewer total vias (approximately 0.26%).

The lower via count did not translate into lower congestion.
Residual congestion remained predominantly via-related on met5.

The placement-based routability score also worsened slightly,
from 0.9841 to 0.9897.

## 6. Conclusion

The 57% density experiment did not improve the physical
implementation compared with the 60% candidate.

Candidate C is therefore rejected as the preferred placement.

Candidate B, using a 60% target density and routability-driven
placement, remains the preferred pre-CTS placement candidate.

The experiment demonstrates that reducing placement density
does not necessarily reduce routing congestion. Placement
distribution, net geometry and via demand must also be considered.

These are pre-CTS global-routing results, not detailed-routing
or signoff results.

## 7. Deliverables

Scripts:
- flow/day18_density_optimization.tcl
- flow/day18_density57_global_route.tcl

Reports:
- reports/placement/day18_density57_placement.log
- reports/placement/day18_density57_global_route.log
- reports/placement/day18_density57_congestion.rpt

Results:
- results/placement/day18_density57_global_place.odb
- results/placement/day18_density57_global_place.def
- results/placement/day18_density57_detailed_place.odb
- results/placement/day18_density57_detailed_place.def
- results/placement/day18_density57_global_route.odb
- results/placement/day18_density57_global_route.def
- results/placement/day18_density57_global_route.guide

Preferred candidate: Day17 Candidate B (60% density).
Rejected experiment: Day18 Candidate C (57% density).

Next milestone: Day19 placement selection and checkpoint freeze.
