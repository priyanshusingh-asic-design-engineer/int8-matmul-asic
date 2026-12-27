# ============================================================
# Day 18: CUGR Validation of 57% Density Placement
# Platform: SKY130HD
# Input: Day18 density57 detailed placement
# ============================================================

set input_odb "results/placement/day18_density57_detailed_place.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set guide_file "results/placement/day18_density57_global_route.guide"
set congestion_file "reports/placement/day18_density57_congestion.rpt"
set output_odb "results/placement/day18_density57_global_route.odb"
set output_def "results/placement/day18_density57_global_route.def"

# Load technology
read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Load Candidate C
read_db $input_odb

# Remove only the previously verified orphaned zero_ net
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
        error "Refusing to remove zero_: unexpected properties."
    }
}

read_sdc $input_sdc

# Official SKY130HD RC configuration
source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.1

# Pin access
pin_access

# Same CUGR configuration used on Day17
global_route \
    -guide_file $guide_file \
    -congestion_iterations 10 \
    -congestion_report_file $congestion_file \
    -congestion_report_iter_step 5 \
    -use_cugr \
    -verbose

# Estimate global-route parasitics
estimate_parasitics -global_routing

puts "\n========== DAY18 DENSITY57 CONGESTION =========="
report_congestion

puts "\n========== DAY18 DENSITY57 WIRE LENGTH =========="
report_wire_length -global_route -summary

puts "\n========== DAY18 DENSITY57 TIMING =========="
report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

write_db $output_odb
write_def $output_def

puts "\nDay18 density57 global routing completed."

exit
