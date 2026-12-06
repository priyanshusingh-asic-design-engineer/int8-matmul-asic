
# Day 7 – RTL Synthesis and Technology Mapping

## 1. Objective

Perform RTL synthesis of the INT8 matrix multiplication accelerator
using Yosys and map the synthesized logic to SKY130HD standard cells.

## 2. Tools and Technology

- Synthesis tool: Yosys 0.52
- Technology: SKY130HD
- Library: sky130_fd_sc_hd
- Process corner: Typical
- Temperature: 25 C
- Supply voltage: 1.8 V
- Top module: int8_matmul_accelerator

## 3. RTL Modules

- int8_multiplier.sv
- mac_lane.sv
- mac_array_8lane.sv
- matmul_controller.sv
- int8_matmul_accelerator.sv

## 4. Synthesis Results

- Reported total cells: 8301
- Yosys scopeinfo entries: 18
- SKY130HD library cell instances: 8283
- Total estimated standard-cell area: 120426.7488
- Sequential area: 76153.0368
- Sequential area percentage: 63.24%
- Combinational area: 44273.712
- Combinational area percentage: 36.76%

## 5. Sequential Cell Mapping

- sky130_fd_sc_hd__edfxtp_1: 2240
- sky130_fd_sc_hd__dfxtp_1: 444
- Total mapped sequential cells: 2684

The 2240 enable flip-flops correspond to the 2240 bits
of register-based matrix storage.

## 6. Memory Implementation

The design contains:

- Matrix A: 512 bits
- Matrix B: 512 bits
- Result matrix C: 1216 bits

Total storage: 2240 bits.

No SRAM macro mapping was performed. The storage was
implemented using standard-cell flip-flops.

## 7. Structural Verification

Yosys final check:

Found and reported 0 problems.

Synthesis completed successfully.

## 8. Output Files

- scripts/day7/synth.ys
- reports/day7/yosys_synthesis.log
- results/day7/int8_matmul_accelerator_generic.v
- results/day7/int8_matmul_accelerator_mapped.v

## 9. Observations

1. The accelerator was successfully mapped to SKY130HD cells.
2. Sequential logic accounts for 63.24% of the estimated cell area.
3. Register-based matrix storage contributes 2240 enable flip-flops.
4. SRAM macro mapping has not yet been performed.
5. The reported area is a synthesis estimate, not the final placed area.
6. Placement, clock-tree synthesis, routing and post-route timing
   analysis have not yet been performed.

## 10. Conclusion

The baseline RTL synthesis and SKY130HD technology mapping
were completed successfully. The mapped netlist and synthesis
statistics are available for subsequent physical design stages.
