# Day 14 – Floorplan Selection and Baseline Freeze

## 1. Objective

Compare four initial floorplan configurations for the
INT8 matrix multiplication accelerator and select a
candidate for the subsequent placement stage.

The experiments use the same synthesized netlist,
SKY130HD technology and initial timing constraints.

## 2. Configurations Evaluated

| Experiment | Target Utilization | Aspect Ratio (H/W) |
|---|---:|---:|
| Day 11 – Low utilization | 30% | 1.0 |
| Day 10 – Square baseline | 40% | 1.0 |
| Day 12 – High utilization | 50% | 1.0 |
| Day 13 – Rectangular | 40% | 0.75 |

## 3. Measured Floorplan Results

| Metric | Day 11 | Day 10 | Day 12 | Day 13 |
|---|---:|---:|---:|---:|
| Effective utilization | 30.1% | 40.1% | 50.2% | 40.2% |
| Die width (um) | 1014.030 | 880.855 | 789.970 | 1014.030 |
| Die height (um) | 1014.030 | 880.855 | 789.970 | 765.520 |
| Core area (um2) | 986446.080 | 739754.483 | 590298.643 | 737807.616 |
| Placement rows | 365 | 316 | 282 | 273 |
| Sites per row | 2160 | 1871 | 1673 | 2160 |
| Standard-cell instances | 36543 | 36543 | 36543 | 36543 |
| Standard-cell area (um2) | 296428.048 | 296428.048 | 296428.048 | 296428.048 |
| I/O net HPWL (um) | 33008.64 | 28572.13 | 25816.39 | 31730.25 |

The HPWL values are estimates from initial I/O pin placement.
They are not routed wirelength measurements.

## 4. Observations

### 4.1 Utilization comparison

Reducing utilization from 40% to 30% increases
the core area and available placement space.

Increasing utilization to 50% reduces core area,
but also reduces available placement whitespace.

The standard-cell area and instance count remain constant
because all configurations use the same mapped netlist.

### 4.2 Aspect-ratio comparison

At approximately 40% utilization, changing the aspect ratio
from 1.0 to 0.75 produces a wider and shorter floorplan.

The rectangular configuration has a higher initial I/O HPWL
than the square configuration.

This does not establish that its final routed wirelength
or congestion will be higher.

### 4.3 I/O HPWL comparison

The measured I/O HPWL values are:

- 30% square: 33008.64 um
- 40% square: 28572.13 um
- 50% square: 25816.39 um
- 40% rectangular: 31730.25 um

The 50% configuration has the lowest initial I/O HPWL.
However, this metric alone cannot determine the best
physical implementation.

## 5. Selected Candidate for Placement

Selected configuration:

**Day 10 – 40% utilization, square aspect ratio.**

Configuration:

| Parameter | Selected value |
|---|---:|
| Platform | SKY130HD |
| Target utilization | 40% |
| Effective utilization | 40.1% |
| Aspect ratio (H/W) | 1.0 |
| Core margin | 10 um |
| Placement site | unithd |
| Core area | 739754.483 um2 |
| Die dimensions | 880.855 x 880.855 um |
| Standard-cell area | 296428.048 um2 |
| Standard-cell instances | 36543 |
| I/O net HPWL | 28572.13 um |

### Selection rationale

1. Provides a compromise between the larger 30% floorplan
   and the more tightly packed 50% floorplan.
2. Retains more placement whitespace than the 50% candidate.
3. Has lower initial I/O HPWL than the 30% and rectangular
   40% configurations.
4. Provides a square geometry as a useful reference for
   future placement and congestion experiments.
5. Preserves the original Day 10 baseline for reproducible
   comparisons.

This is a provisional selection for placement evaluation,
not a claim that the configuration is physically optimal.

## 6. Physical Metrics Not Yet Evaluated

The initial floorplan experiments have not performed:

- Standard-cell placement and legalization
- Placement-based congestion analysis
- Global routing
- Detailed routing
- Extracted parasitic analysis
- Post-placement or post-route STA
- Physical timing closure

Therefore, actual routed wirelength, congestion,
timing and final PPA cannot yet be compared.

The selected candidate may be revised after placement
and congestion analysis.

## 7. Preserved Experiment Artifacts

### Day 10 – 40% square

- flow/day10_floorplan.tcl
- results/floorplan/day10_initial_floorplan.def
- results/floorplan/day10_initial_floorplan.odb
- results/floorplan/day10_pin_placement.tcl
- reports/floorplan/day10_floorplan.log

### Day 11 – 30% square

- flow/day11_floorplan_low_util.tcl
- results/floorplan/day11_floorplan_low_util.def
- results/floorplan/day11_floorplan_low_util.odb
- results/floorplan/day11_pin_placement_low_util.tcl
- reports/floorplan/day11_floorplan_low_util.log

### Day 12 – 50% square

- flow/day12_floorplan_high_util.tcl
- results/floorplan/day12_floorplan_high_util.def
- results/floorplan/day12_floorplan_high_util.odb
- results/floorplan/day12_pin_placement_high_util.tcl
- reports/floorplan/day12_floorplan_high_util.log

### Day 13 – 40% rectangular

- flow/day13_floorplan_aspect_ratio.tcl
- results/floorplan/day13_floorplan_aspect_ratio.def
- results/floorplan/day13_floorplan_aspect_ratio.odb
- results/floorplan/day13_pin_placement.tcl
- reports/floorplan/day13_floorplan_aspect_ratio.log

## 8. Conclusion

Four initial floorplan configurations were generated
and compared using OpenROAD and SKY130HD.

The 40% square configuration is selected as the provisional
candidate for the next placement stage.

All alternative configurations are preserved for
subsequent comparison.

The final physical-design decision will be based on
measured placement, congestion, routing and timing results,
rather than initial floorplan geometry alone.
