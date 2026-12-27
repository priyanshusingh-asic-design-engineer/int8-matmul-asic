# ============================================================
# DAY 16: TIMING-DRIVEN PLACEMENT
# Design: INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Tool: OpenROAD
# ============================================================

# ------------------------------------------------------------
# 1. Technology and file configuration
# ------------------------------------------------------------

set platform_dir "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform_dir/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform_dir/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Start from the same post-PDN database used by Day 15.
# This database is before global placement.
set input_db "results/placement/day15_rc_after_pdn.odb"
set sdc_file "constraints/int8_matmul_accel.sdc"

# Day 16 output databases and DEF.
set gp_db "results/placement/day16_timing_driven_global_place.odb"
set final_db "results/placement/day16_timing_driven_detailed_place.odb"
set final_def "results/placement/day16_timing_driven_detailed_place.def"

# Timing reports.
set gp_setup_report "reports/placement/day16_after_gp_setup_paths.rpt"
set gp_hold_report "reports/placement/day16_after_gp_hold_paths.rpt"
set final_setup_report "reports/placement/day16_after_detail_setup_paths.rpt"
set final_hold_report "reports/placement/day16_after_detail_hold_paths.rpt"

# Placement reports.
set detailed_report "reports/placement/day16_detailed_placement.rpt"
set placement_check "reports/placement/day16_placement_check.rpt"

file mkdir results/placement
file mkdir reports/placement

# ------------------------------------------------------------
# 2. Verify required input files
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty $input_db $sdc_file] {
    if {![file exists $file]} {
        error "Required input file does not exist: $file"
    }
}

# ------------------------------------------------------------
# 3. Load technology, library and design database
# ------------------------------------------------------------

puts "\n========== LOADING SKY130HD TECHNOLOGY =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

puts "\n========== LOADING DAY 15 POST-PDN DATABASE =========="

read_db $input_db
read_sdc $sdc_file

# ------------------------------------------------------------
# 4. Configure SKY130HD RC
# ------------------------------------------------------------

puts "\n========== CONFIGURING SKY130HD RC =========="

source "$platform_dir/setRC.tcl"
report_layer_rc

# ------------------------------------------------------------
# 5. Timing-driven global placement
# ------------------------------------------------------------

puts "\n========== DAY 16 TIMING-DRIVEN GLOBAL PLACEMENT =========="

global_placement \
    -density 0.60 \
    -random_seed 1 \
    -force_center_initial_place \
    -timing_driven \
    -timing_driven_net_reweight_overflow {64 20} \
    -timing_driven_net_weight_max 5.0 \
    -timing_driven_nets_percentage 10.0 \
    -keep_resize_below_overflow 0.0

puts "\n========== SAVING DAY 16 GLOBAL PLACEMENT DATABASE =========="

write_db $gp_db

# ------------------------------------------------------------
# 6. Estimate parasitics after global placement
# ------------------------------------------------------------

puts "\n========== ESTIMATING GLOBAL PLACEMENT PARASITICS =========="

estimate_parasitics -placement

puts "\n========== GLOBAL PLACEMENT SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full > $gp_setup_report

puts "\n========== GLOBAL PLACEMENT HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full > $gp_hold_report

# ------------------------------------------------------------
# 7. Detailed placement and legalization
# ------------------------------------------------------------

puts "\n========== DAY 16 DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $detailed_report

# ------------------------------------------------------------
# 8. Final placement parasitics and timing analysis
# ------------------------------------------------------------

puts "\n========== ESTIMATING FINAL PLACEMENT PARASITICS =========="

estimate_parasitics -placement

puts "\n========== FINAL SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full > $final_setup_report

puts "\n========== FINAL HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full > $final_hold_report

# ------------------------------------------------------------
# 9. Verify placement legality
# ------------------------------------------------------------

puts "\n========== FINAL PLACEMENT CHECK =========="

check_placement \
    -verbose \
    -report_file_name $placement_check

# ------------------------------------------------------------
# 10. Report area and save final results
# ------------------------------------------------------------

puts "\n========== FINAL DESIGN AREA =========="

report_design_area

puts "\n========== SAVING DAY 16 RESULTS =========="

write_def $final_def
write_db $final_db

puts "\n========== DAY 16 TIMING-DRIVEN PLACEMENT COMPLETE =========="

puts "Global placement database: $gp_db"
puts "Detailed placement database: $final_db"
puts "Placement DEF: $final_def"
puts "Setup report: $final_setup_report"
puts "Hold report: $final_hold_report"
