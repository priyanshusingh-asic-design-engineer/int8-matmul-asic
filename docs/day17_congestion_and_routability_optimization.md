# Day 17: Congestion Analysis and Routability Optimization

## 1. Objective

Analyze global-route congestion of the 8x8 INT8 matrix
multiplication accelerator and evaluate routability-driven
placement using OpenROAD and SKY130HD.

## 2. Experimental setup

- Platform: SKY130HD
- Router: CUGR
- Signal routing layers: met1-met5
- Clock routing layers: met3-met5
- Effective routing-layer adjustment: 0.1
- CUGR congestion iterations: 10
- Placement density target: 0.60
- Clock: ideal (pre-CTS)
- RC setup: official SKY130HD setRC.tcl

Both candidates use the same routing configuration.

## 3. Candidate A: Day16D placement

Input:
results/placement/day16_setup_repaired_detailed_place.odb

Results:
- Global-route wire length: 2,308,063 um
- Total vias: 231,051
- Total congestion: 77.92
- Maximum edge overflow: 2.19
- Wire overflow: 57.14
- Via overflow: 20.77
- Congestion report records: 306
- Setup WNS: -0.23 ns
- Setup TNS: -1.22 ns
- Hold WNS: +0.37 ns
- Hold TNS: 0.00 ns

Dominant congestion hotspot:
X = 500-650 um
Y = 350-450 um

## 4. Candidate B: Routability-driven placement

Input:
results/placement/day16_setup_repaired_detailed_place.odb

Placement:
- Timing-driven and routability-driven enabled
- Random seed: 1
- Target density: 0.60
- Routability mode iterations: 1065
- Final placement overflow: 0.0990
- Weighted congestion: 0.9841
- Artificial placement inflation: 9.43%
- Detailed placement legalization: zero illegal cells/sites
- Legalized placement HPWL: 1,547,662.5 um

Global-route results:
- Global-route wire length: 2,323,857 um
- Total vias: 209,927
- Total congestion: 14.45
- Maximum edge overflow: 0.41
- Wire overflow: 0.00
- Via overflow: 14.45
- Congestion report records: 64
- Setup WNS: -0.25 ns
- Setup TNS: -1.80 ns
- Hold WNS: +0.36 ns
- Hold TNS: 0.00 ns

Residual congestion:
- 63 met5 via congestion records
- 1 met4 via congestion record
- No single net dominates the reported records
- Congestion is spatially distributed rather than concentrated
  in the original central-right hotspot.

Actual detailed-placement cell area:
- Movable instance area: 359,911.43 um^2
- Fixed instance area: 12,334.33 um^2
- Combined area: approximately 372,245.76 um^2

The placer-reported artificial inflation is not an increase
in the actual standard-cell area.

## 5. Candidate comparison

| Metric | Candidate A | Candidate B |
|---|---:|---:|
| Total congestion | 77.92 | 14.45 |
| Maximum edge overflow | 2.19 | 0.41 |
| Wire overflow | 57.14 | 0.00 |
| Via overflow | 20.77 | 14.45 |
| Congestion records | 306 | 64 |
| Wire length (um) | 2,308,063 | 2,323,857 |
| Total vias | 231,051 | 209,927 |
| Setup WNS (ns) | -0.23 | -0.25 |
| Setup TNS (ns) | -1.22 | -1.80 |
| Hold WNS (ns) | +0.37 | +0.36 |
| Hold TNS (ns) | 0.00 | 0.00 |

## 6. Analysis

Routability-driven placement reduced total CUGR congestion
by approximately 81.45%.

Maximum edge overflow decreased by approximately 81.28%.
Wire overflow was eliminated in the CUGR summary, while
residual via overflow remained, predominantly on met5.

The number of congestion report records decreased by
approximately 79.1%.

Global-route wire length increased by approximately 0.68%.
Total via count decreased by approximately 9.14%.

Setup timing degraded slightly:
- WNS worsened by 0.02 ns.
- TNS worsened by 0.58 ns.

Hold timing remained positive.

## 7. Conclusion and candidate selection

Candidate B is selected as the preferred Day17 placement
candidate because it substantially improves global-route
congestion with a small wire-length and setup-timing penalty.

Candidate A is retained as the original baseline.

No further placement-density or floorplan changes are
made at this stage. Residual met5 via congestion will be
reassessed during subsequent routing stages.

These are pre-CTS global-routing experimental results,
not final detailed-routing or signoff results.

## 8. Main artifacts

Scripts:
- flow/day17_congestion_analysis.tcl
- flow/day17_routability_placement.tcl
- flow/day17_routability_global_route.tcl

Reports:
- reports/placement/day17_global_route.log
- reports/placement/day17_congestion.rpt
- reports/placement/day17_routability_placement.log
- reports/placement/day17_routability_global_route.log
- reports/placement/day17_routability_congestion.rpt

Preferred candidate:
- results/placement/day17_routability_detailed_place.odb
- results/placement/day17_routability_global_route.odb

Baseline:
- results/placement/day16_setup_repaired_detailed_place.odb
- results/placement/day17_global_route.odb
