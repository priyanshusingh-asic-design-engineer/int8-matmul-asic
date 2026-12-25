# Day 13 – Floorplan Experiment C: Aspect Ratio

## 1. Objective

Investigate the effect of floorplan aspect ratio on the
INT8 matrix multiplication accelerator using OpenROAD
and SKY130HD.

The target utilization is kept at 40%, while the aspect
ratio is changed from 1.0 to 0.75.

OpenROAD aspect ratio is defined as height divided by width.

## 2. Experimental Configuration

| Parameter | Value |
|---|---:|
| Platform | SKY130HD |
| Placement site | unithd |
| Target utilization | 40% |
| Aspect ratio (H/W) | 0.75 |
| Core margin | 10 um |
| Horizontal pin layer | met3 |
| Vertical pin layer | met2 |
| Signal routing layers | met1-met5 |

The synthesized netlist and timing constraints are unchanged.

## 3. Floorplan Results

| Metric | Result |
|---|---:|
| Die width | 1014.030 um |
| Die height | 765.520 um |
| Core width | 993.600 um |
| Core height | 742.560 um |
| Core area | 737807.616 um2 |
| Standard-cell area | 296428.048 um2 |
| Effective utilization | 40.2% |
| Standard-cell instances | 36543 |
| Placement rows | 273 |
| Sites per row | 2160 |

The dimensions reflect legal placement-site and row alignment.

## 4. I/O Pin Placement

| Metric | Result |
|---|---:|
| Total I/O pins | 62 |
| Successfully placed pins | 62 |
| Unplaced pins | 0 |
| I/O groups | 3 |
| I/O net HPWL | 31730.25 um |

The reported HPWL is a pin-net geometric estimate,
not actual routed wirelength.

## 5. Comparison Against Day 10 Square Baseline

| Metric | Day 10: AR 1.0 | Day 13: AR 0.75 |
|---|---:|---:|
| Target utilization | 40% | 40% |
| Effective utilization | 40.1% | 40.2% |
| Die width | 880.855 um | 1014.030 um |
| Die height | 880.855 um | 765.520 um |
| Core area | 739754.483 um2 | 737807.616 um2 |
| Placement rows | 316 | 273 |
| Sites per row | 1871 | 2160 |
| I/O net HPWL | 28572.13 um | 31730.25 um |
| Standard-cell instances | 36543 | 36543 |

## 6. Observations

1. The aspect ratio change produces a wider and shorter
   floorplan.
2. Core area remains approximately constant because
   utilization and cell area are held constant.
3. Placement rows decrease from 316 to 273.
4. Sites per row increase from 1871 to 2160.
5. I/O net HPWL increases from 28572.13 um to
   31730.25 um, approximately 11.05%.

The increased HPWL does not establish increased routed
wirelength or congestion. Those metrics require physical
placement and routing.

## 7. Generated Artifacts

Tcl script:
flow/day13_floorplan_aspect_ratio.tcl

DEF:
results/floorplan/day13_floorplan_aspect_ratio.def

OpenROAD database:
results/floorplan/day13_floorplan_aspect_ratio.odb

Pin-placement Tcl:
results/floorplan/day13_pin_placement.tcl

Execution log:
reports/floorplan/day13_floorplan_aspect_ratio.log

## 8. Limitations

This is an initial floorplan experiment.

The following have not been performed:
- Tapcell insertion
- Power distribution network generation
- Standard-cell placement
- Clock-tree synthesis
- Global routing
- Detailed routing
- Parasitic extraction

Consequently, actual congestion, routed wirelength and
timing performance have not been evaluated.

## 9. Conclusion

The rectangular 40% utilization floorplan was successfully
generated and verified using OpenROAD and SKY130HD.

All 62 I/O pins were placed, with zero unplaced pins.

This experiment completes the aspect-ratio comparison
against the square Day 10 baseline and preserves the
rectangular candidate for subsequent physical-design work.
