# ============================================================
# DAY 16C: LONG-WIRE REPAIR
# Platform: SKY130HD
# Starting point: Day 16B repaired placement
# ============================================================

set platform_dir "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform_dir/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform_dir/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_db "results/placement/day16_repaired_detailed_place.odb"
set sdc_file "constraints/int8_matmul_accel.sdc"

set final_db "results/placement/day16_wire_repaired_detailed_place.odb"
set final_def "results/placement/day16_wire_repaired_detailed_place.def"

set post_report "reports/placement/day16_wire_repair_violations.rpt"
set dpl_report "reports/placement/day16_wire_repair_detailed_placement.rpt"

file mkdir results/placement
file mkdir reports/placement

# 1. Verify inputs
foreach file [list $tech_lef $cell_lef $liberty $input_db $sdc_file] {
    if {![file exists $file]} {
        error "Required file missing: $file"
    }
}

# 2. Load technology and design
puts "\n========== LOADING SKY130HD =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

puts "\n========== LOADING DAY 16B REPAIRED DATABASE =========="

read_db $input_db
read_sdc $sdc_file

source "$platform_dir/setRC.tcl"

# 3. Estimate parasitics
puts "\n========== PRE-REPAIR PARASITIC ESTIMATION =========="

estimate_parasitics -placement

report_worst_slack -max
report_tns -max

# 4. Long-wire repair
puts "\n========== RUNNING LONG-WIRE REPAIR =========="

repair_design \
    -max_wire_length 200 \
    -max_utilization 60 \
    -verbose

# 5. Legalize inserted buffers
puts "\n========== DETAILED PLACEMENT =========="

detailed_placement -report_file_name $dpl_report

# 6. Re-estimate parasitics
puts "\n========== POST-REPAIR PARASITIC ESTIMATION =========="

estimate_parasitics -placement

# 7. Electrical violations
puts "\n========== POST-REPAIR ELECTRICAL VIOLATIONS =========="

report_check_types -max_slew -max_capacitance -max_fanout -violators -verbose > $post_report

# 8. Timing
puts "\n========== POST-REPAIR TIMING =========="

report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

# 9. Placement verification
puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose

# 10. Area
puts "\n========== DESIGN AREA =========="

report_design_area

# 11. Save separate results
puts "\n========== SAVING LONG-WIRE REPAIR RESULTS =========="

write_def $final_def
write_db $final_db

puts "\n========== DAY 16C LONG-WIRE REPAIR COMPLETE =========="

puts "Database: $final_db"
puts "DEF: $final_def"
puts "Violation report: $post_report"
