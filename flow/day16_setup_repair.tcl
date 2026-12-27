# ============================================================
# DAY 16D: SETUP TIMING REPAIR
# Platform: SKY130HD
# Starting point: Day 16C long-wire repaired placement
# ============================================================

set platform_dir "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform_dir/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform_dir/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_db "results/placement/day16_wire_repaired_detailed_place.odb"
set sdc_file "constraints/int8_matmul_accel.sdc"

set final_db "results/placement/day16_setup_repaired_detailed_place.odb"
set final_def "results/placement/day16_setup_repaired_detailed_place.def"

set setup_report "reports/placement/day16_setup_repair_paths.rpt"
set violation_report "reports/placement/day16_setup_repair_violations.rpt"
set dpl_report "reports/placement/day16_setup_repair_legalization.rpt"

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

puts "\n========== LOADING DAY 16C DATABASE =========="

read_db $input_db
read_sdc $sdc_file

source "$platform_dir/setRC.tcl"

# ------------------------------------------------------------
# 3. Pre-repair timing analysis
# ------------------------------------------------------------

puts "\n========== PRE-REPAIR TIMING =========="

estimate_parasitics -placement

report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 4. Setup timing repair
# ------------------------------------------------------------

puts "\n========== RUNNING SETUP TIMING REPAIR =========="

repair_timing \
    -setup \
    -max_utilization 60 \
    -verbose

# ------------------------------------------------------------
# 5. Detailed placement
# ------------------------------------------------------------

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $dpl_report

# ------------------------------------------------------------
# 6. Post-repair parasitic estimation
# ------------------------------------------------------------

puts "\n========== POST-REPAIR PARASITIC ESTIMATION =========="

estimate_parasitics -placement

# ------------------------------------------------------------
# 7. Post-repair timing
# ------------------------------------------------------------

puts "\n========== POST-REPAIR SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks -path_delay max -group_path_count 10 -fields {capacitance slew fanout net} -format full > $setup_report

puts "\n========== POST-REPAIR HOLD TIMING =========="

report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 8. Electrical violations
# ------------------------------------------------------------

puts "\n========== POST-REPAIR DESIGN RULE VIOLATIONS =========="

report_check_types -max_slew -max_capacitance -max_fanout -violators -verbose > $violation_report

# ------------------------------------------------------------
# 9. Placement verification
# ------------------------------------------------------------

puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose

# ------------------------------------------------------------
# 10. Area and saving
# ------------------------------------------------------------

puts "\n========== FINAL DESIGN AREA =========="

report_design_area

puts "\n========== SAVING SETUP-REPAIRED DESIGN =========="

write_def $final_def
write_db $final_db

puts "\n========== DAY 16D SETUP REPAIR COMPLETE =========="

puts "Database: $final_db"
puts "DEF: $final_def"
puts "Setup report: $setup_report"
puts "Violation report: $violation_report"
