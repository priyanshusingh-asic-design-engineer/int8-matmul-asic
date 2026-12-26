
# ============================================================
# DAY 15: PLACEMENT BASELINE
# Design: INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Flow: OpenROAD
# ============================================================

# ------------------------------------------------------------
# 1. Technology and file configuration
# ------------------------------------------------------------

set platform_dir "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform_dir/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform_dir/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_db "results/floorplan/day10_initial_floorplan.odb"
set sdc_file "constraints/int8_matmul_accel.sdc"

set pdn_db "results/placement/day15_rc_after_pdn.odb"
set gp_db "results/placement/day15_rc_global_place.odb"
set final_db "results/placement/day15_rc_detailed_place.odb"
set final_def "results/placement/day15_rc_detailed_place.def"

set detailed_report "reports/placement/day15_rc_detailed_placement.rpt"
set placement_check "reports/placement/day15_rc_placement_check.rpt"

# ------------------------------------------------------------
# 2. Verify required input files
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty \
                   $input_db $sdc_file] {
    if {![file exists $file]} {
        error "Required input file does not exist: $file"
    }
}

puts "\n========== LOADING SKY130HD TECHNOLOGY =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

# ------------------------------------------------------------
# 3. Load the selected Day 10 floorplan
# ------------------------------------------------------------

puts "\n========== LOADING DAY 10 FLOORPLAN DATABASE =========="

read_db $input_db
read_sdc $sdc_file

# ------------------------------------------------------------
# 3A. Configure official SKY130HD parasitic estimation
# ------------------------------------------------------------

puts "\\n========== CONFIGURING SKY130HD RC =========="

source "$platform_dir/setRC.tcl"

report_layer_rc


# ------------------------------------------------------------
# 4. Establish global power connections
# ------------------------------------------------------------

puts "\n========== ESTABLISHING GLOBAL POWER CONNECTIONS =========="

source "$platform_dir/global_connect.tcl"

global_connect

# ------------------------------------------------------------
# 5. Insert SKY130HD tapcells
# ------------------------------------------------------------

puts "\n========== INSERTING TAPCELLS =========="

tapcell \
    -distance 14 \
    -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1

# ------------------------------------------------------------
# 6. Generate power distribution network
# ------------------------------------------------------------

puts "\n========== GENERATING POWER DISTRIBUTION NETWORK =========="

source "$platform_dir/pdn.tcl"

global_connect
pdngen

puts "\n========== CHECKING FIXED INSTANCES =========="

check_placement -fixed -verbose

write_db $pdn_db

# ------------------------------------------------------------
# 7. Global placement
# ------------------------------------------------------------

puts "\n========== GLOBAL PLACEMENT =========="

# SKY130HD platform default placement density = 0.60.
# Timing-driven and routability-driven modes are deliberately
# disabled for this initial baseline.

global_placement \
    -density 0.60 \
    -random_seed 1 \
    -force_center_initial_place

write_db $gp_db

# ------------------------------------------------------------
# 8. Estimate placement parasitics
# ------------------------------------------------------------

puts "\n========== ESTIMATING PLACEMENT PARASITICS =========="

estimate_parasitics -placement

# ------------------------------------------------------------
# 9. Detailed placement and legalization
# ------------------------------------------------------------

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $detailed_report

# ------------------------------------------------------------
# 10. Final placement verification
# ------------------------------------------------------------

puts "\n========== FINAL PLACEMENT CHECK =========="

estimate_parasitics -placement

check_placement \
    -verbose \
    -report_file_name $placement_check

# ------------------------------------------------------------
# 11. Report area and save results
# ------------------------------------------------------------

puts "\n========== FINAL DESIGN AREA =========="

report_design_area

puts "\n========== SAVING PLACED DESIGN =========="

write_def $final_def
write_db $final_db

puts "\n========== DAY 15 RC-CONFIGURED PLACEMENT COMPLETE =========="

puts "PDN database: $pdn_db"
puts "Global placement database: $gp_db"
puts "Detailed placement database: $final_db"
puts "Placement DEF: $final_def"
