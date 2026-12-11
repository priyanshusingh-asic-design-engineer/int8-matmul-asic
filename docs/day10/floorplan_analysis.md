# Day 10 – Initial Floorplan Analysis

## 1. Objective

Generate the initial physical floorplan of the frozen
INT8 matrix-multiply accelerator using OpenROAD and SKY130HD.

The work includes:
- Technology and standard-cell library loading
- Floorplan initialization
- Placement-row generation
- Routing-track generation
- I/O pin placement
- Tapcell insertion
- Power-distribution network generation

## 2. Design and technology

| Parameter | Value |
|---|---|
| Design | int8_matmul_accelerator |
| Architecture | 8x8 INT8 matrix multiplication |
| Technology | SKY130HD |
| Library corner | TT, 25C, 1.8V |
| Placement site | unithd |
| Site width | 0.46 um |
| Row height | 2.72 um |
| Clock period | 10 ns |
| Target frequency | 100 MHz |

## 3. Tool versions

| Tool | Version |
|---|---|
| OpenROAD | 26Q4-2853-g93e80ffb10 |
| Container Yosys | 0.68+post |
| Baseline synthesis Yosys | 0.52 |
| OpenSTA used for Day 8 | 2.0.17 |

The physical floorplan used the previously synthesized
and SKY130HD-mapped netlist. No resynthesis was performed
during this floorplan run.

## 4. Input design

Mapped netlist:
results/day8/int8_matmul_accelerator_sta.v

Timing constraints:
constraints/int8_matmul_accelerator.sdc

Technology LEF:
sky130_fd_sc_hd.tlef

Standard-cell LEF:
sky130_fd_sc_hd_merged.lef

Liberty:
sky130_fd_sc_hd__tt_025C_1v80.lib

## 5. Floorplan configuration

| Parameter | Setting |
|---|---:|
| Target utilization | 40% |
| Aspect ratio | 1.0 |
| Core-space margin | 20 um |
| Placement site | unithd |
| Horizontal I/O layer | met3 |
| Vertical I/O layer | met2 |
| Tapcell master | sky130_fd_sc_hd__tapvpwrvgnd_1 |
| Tapcell distance | 14 um |

The target utilization and aspect ratio were specified
during initialize_floorplan.

## 6. Measured floorplan dimensions

OpenROAD reported:

Die bounding box:
(0.000, 0.000) to (588.695, 588.695) um

Core bounding box:
(20.240, 21.760) to (568.560, 568.480) um

| Metric | Result |
|---|---:|
| Die width | 588.695 um |
| Die height | 588.695 um |
| Core width | 548.320 um |
| Core height | 546.720 um |
| Core area | 299,777.510 um2 |
| Original functional cell area | 120,426.749 um2 |
| Effective utilization after initialization | 40.2% |

The small differences from the nominal square dimensions
are due to snapping the core boundaries to legal placement
site and row locations.

## 7. Placement rows and I/O pins

OpenROAD created:
- 201 placement rows
- 1,192 placement sites per row

I/O pin placement:
- Total I/O pins: 51
- Assigned I/O pins: 51
- Unassigned I/O pins: 0
- I/O pin groups: 4
- I/O nets HPWL: 16,262.32 um

Pin grouping:
- Top: clock and computation control
- Left: matrix write interface
- Right: result read interface
- Bottom: status and result outputs

## 8. Tapcell insertion

Tapcell master:
sky130_fd_sc_hd__tapvpwrvgnd_1

Tapcell insertion distance:
14 um

Total tapcells inserted:
3,958

After tapcell insertion and PDN generation, OpenROAD
reported:

- Design area: 125,379 um2
- Utilization: approximately 42%

The increase from the initial 40.2% utilization is
primarily associated with inserted physical-only tapcells.

## 9. Power distribution network

The SKY130HD platform PDN configuration was used.

Standard-cell power distribution:
- met1 follow-pin rails
- met4 power straps
- met5 power straps

Connections:
- met1 to met4
- met4 to met5

OpenROAD reported successful insertion of the standard-cell
power grid.

Warnings for CORE_macro_grid_1 and CORE_macro_grid_2
were reported because no macro instances were present.
The standard-cell grid was inserted successfully.

## 10. Generated artifacts

OpenROAD generated:

results/day10/floorplan_base.odb
results/day10/floorplan_base.def
results/day10/floorplan_base.sdc

Execution log:

reports/day10/floorplan_base.log

Floorplan configuration:

floorplan/configs/floorplan_base.tcl

## 11. Day 8 timing context

The previously measured pre-layout STA results are:

- Clock period: 10 ns
- WNS: -9.493 ns
- TNS: -938.802 ns

These are Day 8 pre-layout results. No new timing
analysis or timing closure is claimed by this floorplan run.

## 12. Scope and limitations

Completed:
- Floorplan initialization
- Placement-row generation
- Routing-track generation
- I/O pin placement
- Tapcell insertion
- PDN generation
- ODB, DEF and SDC export

Not yet performed:
- Global placement
- Detailed placement and legalization
- Clock-tree synthesis
- Global routing
- Detailed routing
- Parasitic extraction
- Post-route STA
- DRC/LVS verification

The standard-cell logic has not yet undergone global
placement. This is an initial floorplan, not a completed
physical implementation.

## 13. Conclusion

The initial SKY130HD floorplan was successfully generated
for the frozen INT8 matrix-multiply accelerator.

The design uses a nominal 40% target utilization and
1.0 aspect ratio. OpenROAD generated the placement rows,
assigned all 51 I/O pins, inserted 3,958 tapcells and
generated the standard-cell power distribution network.

This floorplan provides the reference configuration for
the subsequent low-, medium- and high-utilization
floorplan experiments.
