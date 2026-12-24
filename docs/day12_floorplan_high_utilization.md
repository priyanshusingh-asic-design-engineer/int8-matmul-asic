# Day 12 – Floorplan Experiment B: High Utilization

## 1. Objective

Evaluate a high-utilization floorplan for the INT8 matrix
multiplication accelerator using OpenROAD and SKY130HD.

Target utilization: 50%

The experiment investigates the effect of higher utilization
on core area, die area, placement rows, available placement
sites and I/O pin geometry.

## 2. Experimental Configuration

| Parameter | Value |
|---|---:|
| Platform | SKY130HD |
| Placement site | unithd |
| Target utilization | 50% |
| Aspect ratio | 1.0 |
| Core margin | 10 um |
| Horizontal pin layer | met3 |
| Vertical pin layer | met2 |
| Signal routing layers | met1-met5 |

The same synthesized netlist and timing constraints were
used as in the earlier floorplan experiments.

## 3. Floorplan Results

| Metric | Result |
|---|---:|
| Die width | 789.970 um |
| Die height | 789.970 um |
| Core area | 590298.643 um2 |
| Core width | 769.580 um |
| Core height | 767.040 um |
| Standard-cell area | 296428.048 um2 |
| Effective utilization | 50.2% |
| Standard-cell instances | 36543 |
| Placement rows | 282 |
| Sites per row | 1673 |

The core geometry was aligned to legal placement-site
coordinates by OpenROAD.

## 4. I/O Pin Placement

| Metric | Result |
|---|---:|
| Total I/O pins | 62 |
| Successfully placed pins | 62 |
| Unplaced pins | 0 |
| I/O groups | 3 |
| I/O net HPWL | 25816.39 um |

Pin groups:
- Matrix write interface: left edge.
- Matrix read interface: right edge.
- Control/status interface: top edge.

The reported HPWL is a geometric estimate, not actual
routed wirelength.

## 5. Comparison Against Previous Experiments

| Metric | Day 11: 30% | Day 10: 40% | Day 12: 50% |
|---|---:|---:|---:|
| Effective utilization | 30.1% | 40.1% | 50.2% |
| Die width (um) | 1014.030 | 880.855 | 789.970 |
| Core area (um2) | 986446.080 | 739754.483 | 590298.643 |
| Standard-cell area (um2) | 296428.048 | 296428.048 | 296428.048 |
| Placement rows | 365 | 316 | 282 |
| Sites per row | 2160 | 1871 | 1673 |
| Standard-cell instances | 36543 | 36543 | 36543 |
| I/O net HPWL (um) | 33008.64 | 28572.13 | 25816.39 |

## 6. Observations

1. Increasing target utilization reduces core and die area.
2. Standard-cell area and instance count remain unchanged.
3. The number of placement rows and available sites decreases.
4. I/O net HPWL is lower in this 50% floorplan than in
   the 30% and 40% configurations.
5. Higher utilization provides less whitespace for
   subsequent placement optimization.

The lower I/O HPWL does not establish lower routed
wirelength, congestion or timing delay.

## 7. Generated Artifacts

Tcl script:
flow/day12_floorplan_high_util.tcl

DEF:
results/floorplan/day12_floorplan_high_util.def

OpenROAD database:
results/floorplan/day12_floorplan_high_util.odb

Pin-placement Tcl:
results/floorplan/day12_pin_placement_high_util.tcl

Execution log:
reports/floorplan/day12_floorplan_high_util.log

## 8. Limitations

This experiment covers initial floorplan generation only.

The following have not been performed:
- Tapcell insertion
- Power distribution network generation
- Standard-cell placement
- Clock-tree synthesis
- Global routing
- Detailed routing
- Parasitic extraction

Therefore, no actual congestion or timing improvement
has yet been demonstrated.

## 9. Conclusion

The 50% utilization floorplan was successfully generated
and verified using OpenROAD and SKY130HD.

All 62 I/O pins were placed, with zero unplaced pins.

This experiment completes the initial low-, medium- and
high-utilization floorplan configurations.

The three configurations are preserved for comparison
in subsequent physical-design experiments.
