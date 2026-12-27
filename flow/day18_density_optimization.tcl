# ============================================================
# Day 18: Placement Density Optimization
# Design: 8x8 INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Candidate C: 57% target placement density
# Input: Immutable Day16D placement checkpoint
# ============================================================

set input_odb "results/placement/day16_setup_repaired_detailed_place.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

# Output files
set gp_odb "results/placement/day18_density57_global_place.odb"
set gp_def "results/placement/day18_density57_global_place.def"

set dp_odb "results/placement/day18_density57_detailed_place.odb"
set dp_def "results/placement/day18_density57_detailed_place.def"

# Load technology
read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Load original Day16D database
read_db $input_odb
read_sdc $input_sdc

# Official SKY130HD RC configuration
source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -placement

puts "\n========== DAY18: 57% DENSITY PLACEMENT =========="

# Same placement parameters as Day17 Candidate B.
# Only target density changes from 0.60 to 0.57.

global_placement \
    -density 0.57 \
    -random_seed 1 \
    -timing_driven \
    -routability_driven \
    -timing_driven_net_reweight_overflow {64 20} \
    -timing_driven_net_weight_max 5.0 \
    -timing_driven_nets_percentage 10.0 \
    -keep_resize_below_overflow 0.0

estimate_parasitics -placement

puts "\n========== GLOBAL PLACEMENT TIMING =========="
report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

write_db $gp_odb
write_def $gp_def

puts "\n========== DAY18 DETAILED PLACEMENT =========="

detailed_placement

estimate_parasitics -placement

puts "\n========== DETAILED PLACEMENT TIMING =========="
report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

write_db $dp_odb
write_def $dp_def

puts "\nDay18 density optimization completed."

exit
