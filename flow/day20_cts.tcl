# ============================================================
# DAY 20: CLOCK TREE SYNTHESIS
# Design: 8x8 INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Input: Frozen Day16D detailed placement checkpoint
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

# Frozen Day16D placement: DO NOT MODIFY
set input_odb "results/placement/day16_setup_repaired_detailed_place.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

# CTS outputs
set final_odb "results/cts/day20_cts_raw.odb"
set final_def "results/cts/day20_cts_raw.def"

# CTS reports
set placement_report "reports/cts/day20_cts_placement.rpt"
set electrical_report "reports/cts/day20_cts_electrical.rpt"
set setup_report "reports/cts/day20_cts_setup_paths.rpt"
set hold_report "reports/cts/day20_cts_hold_paths.rpt"
set setup_skew_report "reports/cts/day20_cts_setup_skew.rpt"
set hold_skew_report "reports/cts/day20_cts_hold_skew.rpt"
set area_report "reports/cts/day20_cts_area.rpt"

file mkdir results/cts
file mkdir reports/cts

# ------------------------------------------------------------
# 1. Verify required input files
# ------------------------------------------------------------

puts "\n========== VERIFYING INPUT FILES =========="

foreach file [list $tech_lef $cell_lef $liberty $input_odb $input_sdc] {
    if {![file exists $file]} {
        error "Required file missing: $file"
    }
    puts "Found: $file"
}

# ------------------------------------------------------------
# 2. Load SKY130HD technology and design
# ------------------------------------------------------------

puts "\n========== LOADING SKY130HD =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

puts "\n========== LOADING FROZEN DAY16D DATABASE =========="

read_db $input_odb
read_sdc $input_sdc

# Official SKY130HD parasitic RC configuration
source "$platform/setRC.tcl"

# Use the same routing-layer assumptions as placement validation
set_routing_layers -signal met1-met5 -clock met3-met5

# ------------------------------------------------------------
# 3. Pre-CTS timing baseline
# ------------------------------------------------------------

puts "\n========== PRE-CTS TIMING =========="

estimate_parasitics -placement

puts "\nPRE-CTS SETUP:"
report_worst_slack -max
report_tns -max

puts "\nPRE-CTS HOLD:"
report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 4. Clock inverter preparation
# ------------------------------------------------------------

puts "\n========== REPAIRING CLOCK INVERTERS =========="

repair_clock_inverters

# ------------------------------------------------------------
# 5. Clock Tree Synthesis
# ------------------------------------------------------------

puts "\n========== RUNNING CLOCK TREE SYNTHESIS =========="

# Dedicated SKY130HD non-inverting clock buffers.
# All five drive strengths are available to CTS.

set cts_buf_list [list \
    sky130_fd_sc_hd__clkbuf_1 \
    sky130_fd_sc_hd__clkbuf_2 \
    sky130_fd_sc_hd__clkbuf_4 \
    sky130_fd_sc_hd__clkbuf_8 \
    sky130_fd_sc_hd__clkbuf_16 \
]

clock_tree_synthesis \
    -buf_list $cts_buf_list \
    -sink_clustering_enable \
    -repair_clock_nets

puts "\n========== CTS COMPLETED =========="

# ------------------------------------------------------------
# 6. Legalize CTS-inserted cells
# ------------------------------------------------------------

puts "\n========== POST-CTS DETAILED PLACEMENT =========="

detailed_placement \
    -report_file_name $placement_report

# ------------------------------------------------------------
# 7. Post-CTS parasitic estimation
# ------------------------------------------------------------

puts "\n========== POST-CTS PARASITIC ESTIMATION =========="

estimate_parasitics -placement

# ------------------------------------------------------------
# 8. Post-CTS setup and hold timing
# ------------------------------------------------------------

puts "\n========== POST-CTS SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $setup_report

puts "\n========== POST-CTS HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full \
    -fields {capacitance slew fanout net} \
    > $hold_report

# ------------------------------------------------------------
# 9. Post-CTS clock skew
# ------------------------------------------------------------

puts "\n========== POST-CTS SETUP CLOCK SKEW =========="

report_clock_skew -setup -digits 4 > $setup_skew_report

puts "\n========== POST-CTS HOLD CLOCK SKEW =========="

report_clock_skew -hold -digits 4 > $hold_skew_report

# ------------------------------------------------------------
# 10. Electrical checks
# ------------------------------------------------------------

puts "\n========== POST-CTS ELECTRICAL VIOLATIONS =========="

report_check_types \
    -violators \
    -max_slew \
    -max_fanout \
    -max_capacitance \
    > $electrical_report

# ------------------------------------------------------------
# 11. Design area and placement legality
# ------------------------------------------------------------

puts "\n========== POST-CTS DESIGN AREA =========="

report_design_area > $area_report

puts "\n========== POST-CTS PLACEMENT LEGALITY =========="

check_placement -verbose

# ------------------------------------------------------------
# 12. Save post-CTS checkpoint
# ------------------------------------------------------------

puts "\n========== SAVING POST-CTS DATABASE =========="

write_db $final_odb
write_def $final_def

puts "\n========== DAY20 CTS COMPLETED =========="

puts "Post-CTS ODB:           $final_odb"
puts "Post-CTS DEF:           $final_def"
puts "Placement report:       $placement_report"
puts "Electrical report:      $electrical_report"
puts "Setup paths:            $setup_report"
puts "Hold paths:             $hold_report"
puts "Setup clock skew:       $setup_skew_report"
puts "Hold clock skew:        $hold_skew_report"
puts "Design area:            $area_report"

exit
