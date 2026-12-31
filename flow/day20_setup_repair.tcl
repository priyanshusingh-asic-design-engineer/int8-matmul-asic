# ============================================================
# DAY 20: POST-CTS SETUP TIMING REPAIR
# Platform: SKY130HD
# Input: Hold-repaired Day20 checkpoint
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_odb "results/cts/day20_cts_hold_repaired.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

# Separate setup-repaired outputs
set output_odb "results/cts/day20_cts_setup_repaired.odb"
set output_def "results/cts/day20_cts_setup_repaired.def"

# Reports
set setup_report "reports/cts/day20_setup_final_paths.rpt"
set hold_report "reports/cts/day20_setup_final_hold_paths.rpt"
set electrical_report "reports/cts/day20_setup_final_electrical.rpt"
set placement_report "reports/cts/day20_setup_repair_placement.rpt"
set area_report "reports/cts/day20_setup_repair_area.rpt"

file mkdir results/cts
file mkdir reports/cts

# ------------------------------------------------------------
# 1. Verify inputs
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty $input_odb $input_sdc] {
    if {![file exists $file]} {
        error "Required file missing: $file"
    }
}

# ------------------------------------------------------------
# 2. Load technology and hold-repaired database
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
# 3. Pre-repair timing
# ------------------------------------------------------------

puts "\n========== PRE-REPAIR SETUP TIMING =========="

report_worst_slack -max
report_tns -max

puts "\n========== PRE-REPAIR HOLD TIMING =========="

report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 4. Setup timing repair only
# ------------------------------------------------------------

puts "\n========== RUNNING SETUP TIMING REPAIR =========="

repair_timing \
    -setup \
    -max_utilization 60 \
    -verbose

# ------------------------------------------------------------
# 5. Detailed placement
# ------------------------------------------------------------

puts "\n========== POST-REPAIR DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $placement_report

# ------------------------------------------------------------
# 6. Re-estimate parasitics
# ------------------------------------------------------------

estimate_parasitics -placement

# ------------------------------------------------------------
# 7. Final setup timing
# ------------------------------------------------------------

puts "\n========== POST-REPAIR SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $setup_report

# ------------------------------------------------------------
# 8. Recheck hold timing
# ------------------------------------------------------------

puts "\n========== POST-REPAIR HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $hold_report

# ------------------------------------------------------------
# 9. Electrical checks
# ------------------------------------------------------------

puts "\n========== ELECTRICAL VIOLATIONS =========="

report_check_types \
    -violators \
    -max_slew \
    -max_fanout \
    -max_capacitance \
    > $electrical_report

# ------------------------------------------------------------
# 10. Area and placement legality
# ------------------------------------------------------------

puts "\n========== DESIGN AREA =========="

report_design_area > $area_report

puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose

# ------------------------------------------------------------
# 11. Save setup-repaired checkpoint
# ------------------------------------------------------------

puts "\n========== SAVING SETUP-REPAIRED DATABASE =========="

write_db $output_odb
write_def $output_def

puts "\n========== DAY20 SETUP REPAIR COMPLETED =========="

puts "ODB: $output_odb"
puts "DEF: $output_def"

exit
