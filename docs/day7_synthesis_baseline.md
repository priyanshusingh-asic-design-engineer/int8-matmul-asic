
# Day 7: SKY130HD Synthesis Baseline

## 1. Objective

Synthesize the INT8 matrix multiplication accelerator
using Yosys and the SKY130HD standard-cell library.

## 2. Technology Information

- Platform: SKY130HD
- Process: 130 nm
- Library: sky130_fd_sc_hd
- PVT corner: TT
- Temperature: 25°C
- Supply voltage: 1.80 V
- Synthesis tool: Yosys 0.68+post

## 3. Synthesis Methodology

1. Read the SystemVerilog RTL.
2. Check design hierarchy.
3. Perform generic synthesis.
4. Unmap sequential enable/reset structures.
5. Map flip-flops using dfflibmap.
6. Map combinational logic using ABC.
7. Exclude restricted low-power and probe cells.
8. Generate mapped statistics.
9. Write the technology-mapped Verilog netlist.

## 4. Generic Synthesis

- Generic cell count: 45,972

This is a technology-independent synthesis result.
Its cell count is not directly comparable to the
technology-mapped standard-cell instance count.

## 5. SKY130HD Technology-Mapped Results

- Reported cell entries: 36,608
- Scopeinfo metadata entries: 65
- Standard-cell instances: 36,543
- Flip-flops: 2,376
- Total mapped cell area: 296,428.048
- Sequential cell area: 47,565.619
- Sequential area percentage: 16.05%
- Combinational cell area: 248,862.429
- Combinational area percentage: 83.95%

Area values are in the units reported by the
selected SKY130HD Liberty library.

## 6. Cell Mapping Validation

The following restricted cell families were excluded:

- sky130_fd_sc_hd__lpflow_*
- sky130_fd_sc_hd__probe*

No instances of these families were found in the
final statistics or mapped Verilog netlist.

## 7. Connectivity Verification

The mapped netlist was read back into Yosys.
The SKY130HD Liberty library was loaded as cell
definitions before running hierarchy and check.

Result:

Found and reported 0 problems.

## 8. Warnings

ABC reported:
- Detection of multi-output cells in the Liberty library.
- A combinational network during ABC processing.

The initial check also reported undriven wires because
the mapped standard-cell definitions were not loaded.
An independent connectivity check with the Liberty
definitions loaded reported zero problems.

## 9. Important Limitations

- No placement or routing has been performed.
- No physical parasitics have been extracted.
- The 10 ns clock target has not yet been validated.
- The mapped area is not the final core or die area.
- This is a standalone Yosys mapping experiment,
  not the final ORFS physical implementation.

## 10. Deliverables

- flow/day7_sky130hd.ys
- reports/synthesis/day7_generic_stat.rpt
- reports/synthesis/day7_sky130hd_stat.rpt
- reports/synthesis/day7_sky130hd.log
- results/synthesis/int8_matmul_accel_sky130hd.v

## 11. Conclusion

The 8x8 INT8 matrix multiplication accelerator
was successfully mapped to SKY130HD standard cells.

The mapped netlist passed an independent
Yosys connectivity check with zero reported problems.
