# Day 11 – Floorplan Experiment A: Low Utilization

## 1. Objective

Evaluate a low-utilization floorplan for the INT8 matrix
multiplication accelerator using OpenROAD and SKY130HD.

Target utilization: 30%

The experiment investigates the effect of reduced
utilization on core area, die area, placement rows,
available placement sites and I/O pin geometry.

## 2. Experimental Configuration

| Parameter | Value |
|---|---:|
| Platform | SKY130HD |
| Placement site | unithd |
| Target utilization | 30% |
| Aspect ratio | 1.0 |
| Core margin | 10 um |
| Horizontal pin layer | met3 |
| Vertical pin layer | met2 |
| Signal routing layers | met1-met5 |

All other design inputs and constraints were kept
consistent with the Day 10 baseline.

## 3. Floorplan Results

| Metric | Result |
|---|---:|
| Die width | 1014.030 um |
| Die height | 1014.030 um |
| Core area | 986446.080 um2 |
| Standard-cell area | 296428.048 um2 |
| Effective utilization | 30.1% |
| Standard-cell instances | 36543 |
| Placement rows | 365 |
| Sites per row | 2160 |

The core dimensions were snapped to legal placement-site
coordinates by OpenROAD.

## 4. I/O Pin Placement

| Metric | Result |
|---|---:|
| Total I/O pins | 62 |
| Successfully placed pins | 62 |
| Unplaced pins | 0 |
| I/O pin groups | 3 |
| I/O net HPWL | 33008.64 um |

Pin groups:
- Matrix write interface: left edge.
- Matrix read interface: right edge.
- Control/status interface: top edge.

The reported HPWL is a pin-net geometric estimate,
not actual routed wirelength.

## 5. Comparison Against Day 10

| Metric | Day 10: 40% | Day 11: 30% |
|---|---:|---:|
| Target utilization | 40% | 30% |
| Effective utilization | 40.1% | 30.1% |
| Die dimensions | 880.855 um square | 1014.030 um square |
| Core area | 739754.483 um2 | 986446.080 um2 |
| Standard-cell area | 296428.048 um2 | 296428.048 um2 |
| Placement rows | 316 | 365 |
| Sites per row | 1871 | 2160 |
| Standard-cell instances | 36543 | 36543 |
| I/O net HPWL | 28572.13 um | 33008.64 um |

## 6. Observations

1. Reducing target utilization from 40% to 30%
   increased the core area.
2. Standard-cell area and instance count remained unchanged.
3. More placement rows and placement sites are available.
4. I/O net HPWL increased from 28572.13 um to
   33008.64 um.
5. The additional whitespace may provide more placement
   flexibility in subsequent physical implementation.

The HPWL increase alone does not establish whether
routing congestion or timing will improve or degrade.

## 7. Generated Artifacts

Tcl script:
flow/day11_floorplan_low_util.tcl

DEF:
results/floorplan/day11_floorplan_low_util.def

OpenROAD database:
results/floorplan/day11_floorplan_low_util.odb

Pin-placement Tcl:
results/floorplan/day11_pin_placement_low_util.tcl

Execution log:
reports/floorplan/day11_floorplan_low_util.log

## 8. Limitations

This experiment only establishes the initial floorplan.

The following have not been performed:
- Tapcell insertion
- Power distribution network generation
- Standard-cell placement
- Clock-tree synthesis
- Global routing
- Detailed routing
- Parasitic extraction

Therefore, congestion and timing improvements have not
yet been demonstrated.

## 9. Conclusion

The 30% utilization floorplan was successfully generated
and verified using OpenROAD and SKY130HD.

All 62 I/O pins were placed, with zero unplaced pins.

The experiment demonstrates the expected increase in
core area and available placement space at lower
utilization.

This configuration is preserved as the low-utilization
candidate for comparison with the 40% baseline and
future higher-utilization experiments.
