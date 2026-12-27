# ============================================================
# Day 17D: Routability-Driven Placement Experiment
# Design: 8x8 INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Input: Day16D setup-repaired placement database
# ============================================================

set input_odb "results/placement/day16_setup_repaired_detailed_place.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

# Output files
set gp_odb "results/placement/day17_routability_global_place.odb"
set gp_def "results/placement/day17_routability_global_place.def"

set dp_odb "results/placement/day17_routability_detailed_place.odb"
set dp_def "results/placement/day17_routability_detailed_place.def"

# Load technology
read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Load Day16D checkpoint
read_db $input_odb
read_sdc $input_sdc

# Load official SKY130HD RC settings
source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5

# Placement-based parasitic estimation
estimate_parasitics -placement

puts "\n========== DAY17 ROUTABILITY-DRIVEN GLOBAL PLACEMENT =========="

# Combined timing-driven and routability-driven optimization.
# Preserve existing Day16D repair buffers.
# Use RUDY-based congestion estimation (default).

global_placement \
    -density 0.60 \
    -random_seed 1 \
    -timing_driven \
    -routability_driven \
    -timing_driven_net_reweight_overflow {64 20} \
    -timing_driven_net_weight_max 5.0 \
    -timing_driven_nets_percentage 10.0 \
    -keep_resize_below_overflow 0.0

# Save global placement checkpoint
estimate_parasitics -placement

puts "\n========== GLOBAL PLACEMENT TIMING =========="
report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

write_db $gp_odb
write_def $gp_def

puts "\n========== DAY17 DETAILED PLACEMENT =========="

# Legalize the placement
detailed_placement

estimate_parasitics -placement

puts "\n========== DETAILED PLACEMENT TIMING =========="
report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# Save final placement candidate
write_db $dp_odb
write_def $dp_def

puts "\nDay17 routability-driven placement completed."
puts "Global placement ODB: $gp_odb"
puts "Detailed placement ODB: $dp_odb"

exit
