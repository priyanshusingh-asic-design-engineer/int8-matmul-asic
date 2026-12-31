# ============================================================
# DAY 20: SELECTIVE SLEW OPTIMIZATION - EXPERIMENT A
# Input: Day20 setup-repaired checkpoint
# Method: Selective drive-strength upsizing
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_odb "results/cts/day20_cts_setup_repaired.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

set output_odb "results/cts/day20_cts_slew_upsized_A.odb"
set output_def "results/cts/day20_cts_slew_upsized_A.def"

set setup_report "reports/cts/day20_slew_A_setup.rpt"
set hold_report "reports/cts/day20_slew_A_hold.rpt"
set electrical_report "reports/cts/day20_slew_A_electrical.rpt"
set placement_report "reports/cts/day20_slew_A_placement.rpt"
set area_report "reports/cts/day20_slew_A_area.rpt"

file mkdir results/cts
file mkdir reports/cts

# ------------------------------------------------------------
# 1. Verify input files
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty $input_odb $input_sdc] {
    if {![file exists $file]} {
        error "Required file missing: $file"
    }
}

# ------------------------------------------------------------
# 2. Load technology and selected checkpoint
# ------------------------------------------------------------

puts "\n========== LOADING SKY130HD =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

read_db $input_odb
read_sdc $input_sdc

set_propagated_clock [get_clocks core_clk]

source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -placement

# ------------------------------------------------------------
# 3. Baseline timing
# ------------------------------------------------------------

puts "\n========== BASELINE TIMING =========="

report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 4. Selective cell upsizing
# ------------------------------------------------------------

puts "\n========== SELECTIVE CELL UPSIZING =========="

# Verify original master before replacing each instance.
# Abort if any instance does not match the expected master.

set replacements {
    _59750_ sky130_fd_sc_hd__o32ai_1 sky130_fd_sc_hd__o32ai_2
    _62571_ sky130_fd_sc_hd__o21ai_0 sky130_fd_sc_hd__o21ai_2
    _66493_ sky130_fd_sc_hd__a21oi_1 sky130_fd_sc_hd__a21oi_2
    _34997_ sky130_fd_sc_hd__and2_0  sky130_fd_sc_hd__and2_2
    _41014_ sky130_fd_sc_hd__o211ai_1 sky130_fd_sc_hd__o211ai_2
}

foreach {inst old_master new_master} $replacements {

    set cell [get_cells -quiet $inst]

    if {[llength $cell] != 1} {
        error "Expected exactly one instance named $inst"
    }

    set actual_master [get_property $cell ref_name]

    if {$actual_master ne $old_master} {
        error "Unexpected master for $inst: expected $old_master, found $actual_master"
    }

    puts "Replacing $inst: $old_master -> $new_master"

    replace_cell $inst $new_master

    set updated_master [get_property $cell ref_name]

    if {$updated_master ne $new_master} {
        error "Replacement failed for $inst"
    }
}

# ------------------------------------------------------------
# 5. Detailed placement legalization
# ------------------------------------------------------------

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $placement_report

# ------------------------------------------------------------
# 6. Parasitic estimation
# ------------------------------------------------------------

puts "\n========== PARASITIC ESTIMATION =========="

estimate_parasitics -placement

# ------------------------------------------------------------
# 7. Setup timing
# ------------------------------------------------------------

puts "\n========== POST-UPSIZING SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $setup_report

# ------------------------------------------------------------
# 8. Hold timing
# ------------------------------------------------------------

puts "\n========== POST-UPSIZING HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $hold_report

# ------------------------------------------------------------
# 9. Electrical violations
# ------------------------------------------------------------

puts "\n========== POST-UPSIZING ELECTRICAL CHECKS =========="

report_check_types \
    -violators \
    -max_slew \
    -max_fanout \
    -max_capacitance \
    > $electrical_report

# ------------------------------------------------------------
# 10. Area
# ------------------------------------------------------------

puts "\n========== POST-UPSIZING DESIGN AREA =========="

report_design_area > $area_report

# ------------------------------------------------------------
# 11. Placement verification
# ------------------------------------------------------------

puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose

# ------------------------------------------------------------
# 12. Save separate experiment checkpoint
# ------------------------------------------------------------

puts "\n========== SAVING EXPERIMENT A =========="

write_db $output_odb
write_def $output_def

puts "\nExperiment A completed."

puts "ODB: $output_odb"
puts "DEF: $output_def"

exit
