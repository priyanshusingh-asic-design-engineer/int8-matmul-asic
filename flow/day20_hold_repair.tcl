# ============================================================
# DAY 20: POST-CTS HOLD TIMING REPAIR
# Platform: SKY130HD
# Input: Raw Day20 CTS checkpoint
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Raw CTS checkpoint -- preserve this file
set input_odb "results/cts/day20_cts_raw.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

# New hold-repaired checkpoint
set output_odb "results/cts/day20_cts_hold_repaired.odb"
set output_def "results/cts/day20_cts_hold_repaired.def"

# Reports
set pre_hold_report "reports/cts/day20_hold_pre_repair.rpt"
set post_hold_report "reports/cts/day20_hold_post_repair.rpt"
set post_setup_report "reports/cts/day20_setup_post_hold_repair.rpt"
set electrical_report "reports/cts/day20_hold_repair_electrical.rpt"
set repair_report "reports/cts/day20_hold_repair_placement.rpt"
set area_report "reports/cts/day20_hold_repair_area.rpt"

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
# 2. Load technology and raw CTS checkpoint
# ------------------------------------------------------------

puts "\n========== LOADING SKY130HD =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

puts "\n========== LOADING RAW CTS CHECKPOINT =========="

read_db $input_odb
read_sdc $input_sdc
set_propagated_clock [get_clocks core_clk]

source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -placement

# ------------------------------------------------------------
# 3. Pre-repair timing
# ------------------------------------------------------------

puts "\n========== PRE-REPAIR HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $pre_hold_report

puts "\n========== PRE-REPAIR SETUP TIMING =========="

report_worst_slack -max
report_tns -max

# ------------------------------------------------------------
# 4. Hold repair only
# ------------------------------------------------------------

puts "\n========== RUNNING HOLD TIMING REPAIR =========="

repair_timing \
    -hold \
    -max_utilization 60 \
    -verbose

# ------------------------------------------------------------
# 5. Legalize inserted cells
# ------------------------------------------------------------

puts "\n========== POST-REPAIR DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $repair_report

# ------------------------------------------------------------
# 6. Re-estimate parasitics
# ------------------------------------------------------------

puts "\n========== POST-REPAIR PARASITIC ESTIMATION =========="

estimate_parasitics -placement

# ------------------------------------------------------------
# 7. Post-repair timing
# ------------------------------------------------------------

puts "\n========== POST-REPAIR HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $post_hold_report

puts "\n========== POST-REPAIR SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $post_setup_report

# ------------------------------------------------------------
# 8. Electrical checks and area
# ------------------------------------------------------------

puts "\n========== ELECTRICAL VIOLATIONS =========="

report_check_types \
    -violators \
    -max_slew \
    -max_fanout \
    -max_capacitance \
    > $electrical_report

puts "\n========== DESIGN AREA =========="

report_design_area > $area_report

# ------------------------------------------------------------
# 9. Placement legality
# ------------------------------------------------------------

puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose

# ------------------------------------------------------------
# 10. Save repaired checkpoint
# ------------------------------------------------------------

puts "\n========== SAVING HOLD-REPAIRED CHECKPOINT =========="

write_db $output_odb
write_def $output_def

puts "\n========== HOLD REPAIR EXPERIMENT COMPLETED =========="

puts "ODB:             $output_odb"
puts "DEF:             $output_def"
puts "Pre-repair hold: $pre_hold_report"
puts "Post-repair hold:$post_hold_report"
puts "Post-repair setup:$post_setup_report"
puts "Electrical:      $electrical_report"
puts "Area:            $area_report"

exit
