# ============================================================
# Day 17: Global Routing and Congestion Analysis
# Design: 8x8 INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Input: Day16D setup-repaired detailed placement database
# ============================================================

# Input files
set input_odb "results/placement/day16_setup_repaired_detailed_place.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

# Output files
set guide_file "results/placement/day17_global_route.guide"
set congestion_file "reports/placement/day17_congestion.rpt"
set wire_report "reports/placement/day17_wire_length.rpt"
set output_odb "results/placement/day17_global_route.odb"
set output_def "results/placement/day17_global_route.def"

# SKY130HD technology files
set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"

read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Load the Day16D placement checkpoint
read_db $input_odb

# Remove the verified orphaned zero_ net.
# Delete only if it is a non-special GROUND net with no connections.
set block [ord::get_db_block]
set zero_net [$block findNet zero_]

if {$zero_net != "NULL"} {
    set zero_sig [$zero_net getSigType]
    set zero_special [$zero_net isSpecial]
    set zero_iterms [llength [$zero_net getITerms]]
    set zero_bterms [llength [$zero_net getBTerms]]

    if {$zero_sig eq "GROUND" && !$zero_special &&
        $zero_iterms == 0 && $zero_bterms == 0} {
        odb::dbNet_destroy $zero_net
        puts "Removed verified orphaned zero_ net."
    } else {
        error "Refusing to remove zero_: its properties are not as expected."
    }
} else {
    puts "No orphaned zero_ net found; no cleanup required."
}

read_sdc $input_sdc

# Load official SKY130HD RC settings
source "$platform/setRC.tcl"

# Configure routing layers
# Signal routing: met1 to met5
# Clock routing:  met3 to met5
set_routing_layers -signal met1-met5 -clock met3-met5

# Match the ORFS CUGR adjustment:
# Original adjustment = 0.2
# CUGR scale          = 0.5
# Effective adjustment = 0.1
set_global_routing_layer_adjustment met1-met5 0.1

# Generate pin access points
pin_access

# Perform global routing using CUGR
global_route \
    -guide_file $guide_file \
    -congestion_iterations 10 \
    -congestion_report_file $congestion_file \
    -congestion_report_iter_step 5 \
    -use_cugr \
    -verbose

# Estimate parasitics using global-routing information
# Keep clocks ideal: CTS has not been performed yet.
estimate_parasitics -global_routing

# Congestion summary
puts "\n========== CONGESTION SUMMARY =========="
report_congestion

# Global-route wire-length report
puts "\n========== GLOBAL ROUTE WIRE LENGTH =========="
report_wire_length -global_route -summary -file $wire_report

# Timing after global routing
puts "\n========== POST-GLOBAL-ROUTE TIMING =========="
report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# Save the Day17 checkpoint
write_db $output_odb
write_def $output_def

puts "\nDay17 global routing analysis completed."
puts "Global-route database: $output_odb"
puts "Global-route DEF:      $output_def"
puts "Routing guides:        $guide_file"
puts "Congestion report:     $congestion_file"
puts "Wire-length report:    $wire_report"

exit
