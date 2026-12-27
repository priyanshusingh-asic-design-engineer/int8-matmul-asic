# ============================================================
# DAY 16B: HIGH-FANOUT AND ELECTRICAL REPAIR
# Platform: SKY130HD
# Starting point: Day 16 detailed placement
# ============================================================

set platform_dir "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform_dir/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform_dir/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_db "results/placement/day16_timing_driven_detailed_place.odb"
set sdc_file "constraints/int8_matmul_accel.sdc"

set final_db "results/placement/day16_repaired_detailed_place.odb"
set final_def "results/placement/day16_repaired_detailed_place.def"

set pre_report "reports/placement/day16_pre_repair_violations.rpt"
set post_report "reports/placement/day16_post_repair_violations.rpt"

set dpl_report "reports/placement/day16_repaired_detailed_placement.rpt"
set check_report "reports/placement/day16_repaired_placement_check.rpt"

file mkdir results/placement
file mkdir reports/placement

# ------------------------------------------------------------
# 1. Verify input files
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty $input_db $sdc_file] {
    if {![file exists $file]} {
        error "Required file missing: $file"
    }
}

# ------------------------------------------------------------
# 2. Load technology and design
# ------------------------------------------------------------

puts "\n========== LOADING SKY130HD =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

puts "\n========== LOADING DAY 16 PLACEMENT =========="

read_db $input_db
read_sdc $sdc_file

source "$platform_dir/setRC.tcl"

# ------------------------------------------------------------
# 3. Estimate placement parasitics
# ------------------------------------------------------------

puts "\n========== PRE-REPAIR PARASITIC ESTIMATION =========="

estimate_parasitics -placement

puts "\n========== PRE-REPAIR TIMING =========="

report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 4. Physical design-rule repair
# ------------------------------------------------------------

puts "\n========== RUNNING REPAIR_DESIGN =========="

repair_design -max_utilization 60 -verbose

# ------------------------------------------------------------
# 5. Legalize inserted and resized cells
# ------------------------------------------------------------

puts "\n========== DETAILED PLACEMENT AFTER REPAIR =========="

detailed_placement -report_file_name $dpl_report

# ------------------------------------------------------------
# 6. Re-estimate parasitics and measure results
# ------------------------------------------------------------

puts "\n========== POST-REPAIR PARASITIC ESTIMATION =========="

estimate_parasitics -placement

puts "\n========== POST-REPAIR ELECTRICAL VIOLATIONS =========="

report_check_types -max_slew -max_capacitance -max_fanout -violators -verbose > $post_report

puts "\n========== POST-REPAIR TIMING =========="

report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 7. Verify placement and report area
# ------------------------------------------------------------

puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose -report_file_name $check_report

puts "\n========== FINAL DESIGN AREA =========="

report_design_area

# ------------------------------------------------------------
# 8. Save independent repaired results
# ------------------------------------------------------------

puts "\n========== SAVING REPAIRED DESIGN =========="

write_def $final_def
write_db $final_db

puts "\n========== DAY 16B REPAIR COMPLETE =========="

puts "Repaired database: $final_db"
puts "Repaired DEF: $final_def"
puts "Post-repair violations: $post_report"
