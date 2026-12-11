# Day 11 – Floorplan Experiment A: Low Utilization

## 1. Objective

Study the effect of reducing target floorplan utilization
from 40% to 30%, while keeping the other floorplan
parameters unchanged.

This is the first floorplan design-space exploration
experiment for the INT8 matrix-multiply accelerator.

## 2. Baseline and experiment configuration

| Parameter | Day 10 baseline | Day 11 Experiment A |
|---|---:|---:|
| Target utilization | 40% | 30% |
| Aspect ratio | 1.0 | 1.0 |
| Core-space margin | 20 um | 20 um |
| Technology | SKY130HD | SKY130HD |
| Placement site | unithd | unithd |
| I/O horizontal layer | met3 | met3 |
| I/O vertical layer | met2 | met2 |
| Mapped netlist | Same | Same |
| SDC | Same | Same |
| PDN configuration | Same | Same |
| Tapcell distance | 14 um | 14 um |

Only the target utilization was changed.
Output directories and output filenames were also changed.

## 3. Tool and technology

OpenROAD:
26Q4-2853-g93e80ffb10

Technology:
SKY130HD

Library:
sky130_fd_sc_hd__tt_025C_1v80.lib

Baseline mapped functional-cell area:
120426.7488 um2

Mapped functional instance count:
8283

## 4. Day 11 floorplan dimensions

OpenROAD reported:

Die bounding box:
(0.000, 0.000) to (673.580, 673.580) um

Core bounding box:
(20.240, 21.760) to (653.200, 652.800) um

| Metric | Day 11 result |
|---|---:|
| Target utilization | 30% |
| Effective utilization after initialization | 30.2% |
| Die width | 673.580 um |
| Die height | 673.580 um |
| Core width | 632.960 um |
| Core height | 631.040 um |
| Core area | 399423.078 um2 |
| Functional cell area | 120426.749 um2 |
| Placement rows | 232 |
| Sites per row | 1376 |

Core dimensions were snapped to legal placement site
and row boundaries.

## 5. I/O pin placement

| Metric | Result |
|---|---:|
| Total I/O pins | 51 |
| I/O pins assigned | 51 |
| I/O pins unassigned | 0 |
| I/O groups | 4 |
| I/O-net HPWL | 18670.24 um |

Pin grouping:
- Top: clock and computation control
- Left: matrix write interface
- Right: result read interface
- Bottom: status and result outputs

## 6. Tapcell and PDN results

Tapcell master:
sky130_fd_sc_hd__tapvpwrvgnd_1

Tapcell insertion distance:
14 um

Inserted tapcells:
5265

After tapcell insertion and PDN generation:

- Reported design area: 127014 um2
- Reported utilization: approximately 32%

The platform standard-cell power grid was generated
successfully.

Warnings for the two macro grids were generated because
the design contains no hard macros.

## 7. Comparison with Day 10 baseline

| Metric | Day 10: 40% | Day 11: 30% |
|---|---:|---:|
| Die width | 588.695 um | 673.580 um |
| Core area | 299777.510 um2 | 399423.078 um2 |
| Effective utilization | 40.2% | 30.2% |
| Placement rows | 201 | 232 |
| Sites per row | 1192 | 1376 |
| Tapcells | 3958 | 5265 |
| I/O pins assigned | 51 | 51 |
| I/O-net HPWL | 16262.32 um | 18670.24 um |
| Final reported utilization | 42% | 32% |

Core area increased by approximately 33.24%.

Die width increased by approximately 14.42%.

Tapcell count increased by approximately 33.02%.

I/O-net HPWL increased by approximately 14.80%.

## 8. Interpretation

Reducing target utilization from 40% to 30% increased
the core area and die dimensions.

The larger floorplan provides more whitespace for later
placement and routing.

The number of tapcells increased because of the larger
physical floorplan.

I/O-net HPWL also increased. This is a pin-placement
measurement and must not be confused with total signal
wirelength or routed wirelength.

No conclusion about routing congestion or timing
improvement can yet be made because global placement,
global routing, detailed routing and post-placement STA
have not been performed.

## 9. Generated artifacts

Configuration:
floorplan/configs/floorplan_expA_low_util.tcl

Execution log:
reports/day11/floorplan_expA_low_util.log

OpenROAD database:
results/day11/floorplan_expA_low_util.odb

DEF:
results/day11/floorplan_expA_low_util.def

SDC:
results/day11/floorplan_expA_low_util.sdc

## 10. Conclusion

Floorplan Experiment A completed successfully at a
30% target utilization.

The actual effective utilization after floorplan
initialization was approximately 30.2%.

The core area increased by approximately 33.24%
compared with the Day 10 40% baseline.

This experiment establishes the low-utilization
floorplan data point for comparison with the
subsequent higher-utilization experiment.

No placement, routing or timing-closure improvement
is claimed at this stage.
