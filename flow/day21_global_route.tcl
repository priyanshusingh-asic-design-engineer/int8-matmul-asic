# ============================================================
# DAY 21: GLOBAL ROUTING
# Design: INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Router: CUGR
# Input: Day20 Experiment E post-CTS checkpoint
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

# ------------------------------------------------------------
# Input and output files
# ------------------------------------------------------------

set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_odb "results/cts/day20_cts_slew_buffer_E.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

set guide_file "results/routing/day21_global_route.guide"
set congestion_file "reports/routing/day21_congestion.rpt"

set output_odb "results/routing/day21_global_route.odb"
set output_def "results/routing/day21_global_route.def"

file mkdir results/routing
file mkdir reports/routing

# ------------------------------------------------------------
# 1. Verify inputs
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty $input_odb $input_sdc] {
    if {![file exists $file]} {
        error "Missing input file: $file"
    }
}

# ------------------------------------------------------------
# 2. Load technology and design
# ------------------------------------------------------------

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

read_db $input_odb
read_sdc $input_sdc

set_propagated_clock [get_clocks core_clk]

# ------------------------------------------------------------
# 3. Safely remove verified orphaned zero_ ground net
# ------------------------------------------------------------

puts "\n========== ORPHANED ZERO NET CHECK =========="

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
        puts "Removed verified orphaned zero_ ground net."

    } else {
        error "Refusing to remove zero_: unexpected properties."
    }

} else {
    puts "No orphaned zero_ net found."
}

# ------------------------------------------------------------
# 4. RC and routing layer configuration
# ------------------------------------------------------------

source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5

# Retain the same explicit 10% layer adjustment used
# in the previous Day18 CUGR experiment.
set_global_routing_layer_adjustment met1-met5 0.1

# ------------------------------------------------------------
# 5. Pin access
# ------------------------------------------------------------

puts "\n========== PIN ACCESS =========="

pin_access

# ------------------------------------------------------------
# 6. Global routing using CUGR
# ------------------------------------------------------------

puts "\n========== DAY21 GLOBAL ROUTING =========="

global_route \
    -guide_file $guide_file \
    -congestion_iterations 10 \
    -congestion_report_file $congestion_file \
    -congestion_report_iter_step 5 \
    -use_cugr \
    -verbose

# ------------------------------------------------------------
# 7. Global-routing parasitic estimation
# ------------------------------------------------------------

puts "\n========== GLOBAL ROUTING PARASITICS =========="

estimate_parasitics -global_routing

# ------------------------------------------------------------
# 8. Congestion analysis
# ------------------------------------------------------------

puts "\n========== DAY21 CONGESTION =========="

report_congestion

# ------------------------------------------------------------
# 9. Wirelength analysis
# ------------------------------------------------------------

puts "\n========== DAY21 WIRE LENGTH =========="

report_wire_length -global_route -summary

# ------------------------------------------------------------
# 10. Post-global-route timing
# ------------------------------------------------------------

puts "\n========== DAY21 SETUP TIMING =========="

report_worst_slack -max
report_tns -max

puts "\n========== DAY21 HOLD TIMING =========="

report_worst_slack -min
report_tns -min

puts "\n========== DAY21 CLOCK SKEW =========="

report_clock_skew -setup -digits 4
report_clock_skew -hold -digits 4

# ------------------------------------------------------------
# 11. Critical timing paths
# ------------------------------------------------------------

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew fanout net} \
    > reports/routing/day21_setup_paths.rpt

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew fanout net} \
    > reports/routing/day21_hold_paths.rpt

# ------------------------------------------------------------
# 12. Electrical checks
# ------------------------------------------------------------

puts "\n========== DAY21 ELECTRICAL CHECKS =========="

report_check_types -violators \
    -max_slew -max_fanout -max_capacitance \
    > reports/routing/day21_electrical.rpt

# ------------------------------------------------------------
# 13. Save global-routing results
# ------------------------------------------------------------

puts "\n========== SAVING DAY21 GLOBAL ROUTING =========="

write_db $output_odb
write_def $output_def

puts "Global routing completed."
puts "Guide: $guide_file"
puts "Congestion: $congestion_file"
puts "ODB: $output_odb"
puts "DEF: $output_def"

exit
