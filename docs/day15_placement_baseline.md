# Day 15 – Standard-Cell Placement Baseline

## 1. Objective

Perform initial standard-cell physical implementation of
the INT8 matrix multiplication accelerator using OpenROAD
and the SKY130HD platform.

The implementation includes:
- Loading the selected Day 10 floorplan.
- Global power connections.
- Tapcell insertion.
- Power distribution network generation.
- Global placement.
- Detailed placement and legalization.
- Placement-level parasitic estimation.

## 2. Selected Floorplan

Source: Day 10 square floorplan.

| Parameter | Value |
|---|---:|
| Platform | SKY130HD |
| Target floorplan utilization | 40% |
| Effective floorplan utilization | 40.1% |
| Aspect ratio | 1.0 |
| Core area | 739754.483 um2 |
| Die dimensions | 880.855 x 880.855 um |
| Standard-cell instances before tapcell insertion | 36543 |

## 3. Tapcell Insertion

Technology tapcell:
sky130_fd_sc_hd__tapvpwrvgnd_1

Tapcell insertion distance: 14 um

Inserted tapcells: 9858

The tapcells are physical-only cells used for well and
substrate bias connections.

## 4. Power Distribution Network

The SKY130HD standard-cell PDN configuration was used.

Supply nets:
- VDD: Power
- VSS: Ground

PDN routing configuration:

| Layer | Function |
|---|---|
| MET1 | Follow-pin power stripes |
| MET4 | Intermediate power straps |
| MET5 | Upper power straps |

Connections:
- MET1 to MET4
- MET4 to MET5

The standard-cell PDN grid was successfully generated.

The two macro-grid warnings indicate that no macro
instances were present in the design.

## 5. Global Placement

Global placement configuration:

| Parameter | Result |
|---|---:|
| Placement density target | 0.60 |
| Random seed | 1 |
| Global placement iterations | 488 |
| Final overflow | 0.0992 |
| Final global-placement HPWL | 850645.54 um |
| Placed cell area reported by GPL | 317201.10 um2 |

The reported global placement overflow is an optimizer
placement metric, not a detailed-routing congestion result.

## 6. Detailed Placement and Legalization

The negotiation legalizer was used.

| Metric | Result |
|---|---:|
| Initial illegal cells | 4240 |
| Initial illegal sites | 11000 |
| Final illegal cells | 0 |
| Final illegal sites | 0 |
| Legalization iterations | 2 |
| Total cell moves | 38718 |
| Total displacement | 108092.1 database units |
| Average displacement | 2.3 um |
| Maximum displacement | 15.3 um |
| Original HPWL | 850645.5 um |
| Legalized HPWL | 930877.8 um |
| HPWL increase | Approximately 9% |

Detailed placement converged with zero reported
illegal cells and zero illegal sites.

## 7. Final Design Area

| Metric | Result |
|---|---:|
| Core area | 739754.48 um2 |
| Movable cell area | 296428.05 um2 |
| Fixed instance area within core | 12334.33 um2 |
| Final design area | 308762 um2 |
| Reported utilization | Approximately 42% |

The fixed instance area includes physical-only cells
such as inserted tapcells.

## 8. RC Configuration

The original placement run did not load the SKY130HD
wire RC data and produced an EST-0018 warning.

A separate RC-configured run was performed using:

/OpenROAD-flow-scripts/flow/platforms/sky130hd/setRC.tcl

This configuration supplies:
- Per-layer resistance and capacitance.
- Via resistance values.
- MET1 signal-wire estimation.
- MET3 clock-wire estimation.

The RC-configured run completed without EST-0018 warnings.

Placement parasitics remain estimated values.
Routed parasitic extraction has not been performed.

## 9. Independent Placement Verification

The detailed placement legalizer reported zero illegal
cells and zero illegal sites.

An additional check_placement invocation was executed
on the RC-configured database and completed without
logged errors.

## 10. Preserved Run A: Original Placement

Script:
flow/day15_placement_baseline.tcl

Databases:
- results/placement/day15_after_pdn.odb
- results/placement/day15_global_place.odb
- results/placement/day15_detailed_place.odb

DEF:
- results/placement/day15_detailed_place.def

Logs:
- reports/placement/day15_placement_baseline.log
- reports/placement/day15_verify_placement.log

This run is preserved as the original placement result.
Its parasitic estimates were made before loading the
official SKY130HD RC configuration.

## 11. Preserved Run B: RC-configured Placement

Script:
flow/day15_placement_rc_configured.tcl

Databases:
- results/placement/day15_rc_after_pdn.odb
- results/placement/day15_rc_global_place.odb
- results/placement/day15_rc_detailed_place.odb

DEF:
- results/placement/day15_rc_detailed_place.def

Logs:
- reports/placement/day15_placement_rc_configured.log
- reports/placement/day15_rc_verify.log

This is the preferred Day 15 database for subsequent
placement-level parasitic and timing experiments.

## 12. Limitations

The following stages have not yet been completed:
- Timing-driven placement optimization.
- Congestion-driven placement optimization.
- Clock-tree synthesis.
- Global routing.
- Detailed routing.
- Extracted parasitic analysis.
- Post-route STA.
- Timing closure.

No routed wirelength, post-route timing or final
congestion improvement is claimed.

## 13. Conclusion

The INT8 matrix multiplication accelerator successfully
completed tapcell insertion, standard-cell PDN generation,
global placement and detailed placement.

The detailed placement legalizer converged with zero
remaining illegal cells and sites.

The official SKY130HD RC configuration was loaded in
a separate run, eliminating the zero-wire-capacitance
EST-0018 warning.

The RC-configured placement database is preserved as
the preferred starting point for the next placement
optimization experiments.
