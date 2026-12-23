# Day 10 – Initial Floorplan Implementation

## 1. Objective

Initialize an initial physical floorplan for the INT8
matrix-multiplication accelerator using OpenROAD and SKY130HD.

## 2. Technology Information

- Platform: SKY130HD
- Standard-cell site: unithd
- Site width: 0.46 um
- Site height: 2.72 um
- Manufacturing grid: 0.005 um
- Routing layers: met1 through met5

## 3. Floorplan Configuration

- Target utilization: 40%
- Aspect ratio: 1.0
- Core margin: 10 um
- Placement site: unithd

## 4. Actual Floorplan Results

| Metric | Result |
|---|---:|
| Die width | 880.855 um |
| Die height | 880.855 um |
| Core width | 860.660 um |
| Core height | 859.520 um |
| Core area | 739754.483 um2 |
| Standard-cell area | 296428.048 um2 |
| Effective utilization | 40.1% |
| Standard-cell instances | 36543 |
| Placement rows | 316 |
| Sites per row | 1871 |

The core coordinates were snapped to legal placement-site
coordinates by OpenROAD.

## 5. Placement Rows and Routing Tracks

The floorplan contains 316 placement rows using the
unithd standard-cell site.

Routing tracks were generated for:
- li1
- met1
- met2
- met3
- met4
- met5

## 6. I/O Pin Placement

Total top-level I/O pins: 62.

| Group | Pin count | Die edge |
|---|---:|---|
| Matrix write interface | 16 | Left |
| Matrix read interface | 40 | Right |
| Control and status | 6 | Top |

Pin layers reported in the generated pin-placement file:
- Left and right edges: met3
- Top edge: met2

OpenROAD successfully assigned all three pin groups.

Reported I/O net HPWL: 28572.13 um.

This is an estimated pin-net HPWL, not routed wirelength.

## 7. Generated Artifacts

Tcl script:
flow/day10_floorplan.tcl

DEF:
results/floorplan/day10_initial_floorplan.def

OpenROAD database:
results/floorplan/day10_initial_floorplan.odb

Pin-placement Tcl:
results/floorplan/day10_pin_placement.tcl

Execution log:
reports/floorplan/day10_floorplan.log

## 8. Implementation Scope and Limitations

This stage establishes the initial floorplan.

The following stages have not yet been performed:
- Tapcell insertion
- Power distribution network generation
- Standard-cell placement
- Clock-tree synthesis
- Global routing
- Detailed routing
- Parasitic extraction

The floorplan utilization is therefore not a post-placement
utilization result.

## 9. Conclusion

The initial SKY130HD floorplan was successfully generated
using a 40% target utilization and square aspect ratio.

OpenROAD generated the placement rows, routing tracks,
I/O pin assignments, DEF and ODB database.

This configuration establishes the initial floorplan
candidate for subsequent floorplan design-space exploration.
