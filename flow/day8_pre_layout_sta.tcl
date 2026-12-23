# ==========================================================
# Day 8: Pre-layout Static Timing Analysis
# Design: INT8 Matrix Multiplication Accelerator
# Technology: SKY130HD
# ==========================================================

# 1. Define SKY130HD platform files

set platform "$::env(FLOW_HOME)/platforms/sky130hd"

set lib "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"

# 2. Verify technology files

foreach file [list $lib $tech_lef $cell_lef] {
    if {![file exists $file]} {
        error "Required technology file not found: $file"
    }
}

# 3. Read technology and standard-cell LEF

read_lef $tech_lef
read_lef $cell_lef

# 4. Read timing library

read_liberty $lib

# 5. Read technology-mapped netlist

read_verilog results/synthesis/int8_matmul_accel_sky130hd.v

# 6. Link design
# No unsupported -no_black_boxes option.

link_design int8_matmul_accel

# 7. Read timing constraints

read_sdc constraints/int8_matmul_accel.sdc

# 8. Report timing units

report_units

# 9. Setup analysis: worst 5 paths

report_checks \
    -path_delay max \
    -group_path_count 5 \
    -sort_by_slack \
    -format full_clock_expanded \
    -fields {slew capacitance fanout input_pin net} \
    > reports/timing/day8_setup_paths.rpt

# 10. Hold analysis: worst 5 paths

report_checks \
    -path_delay min \
    -group_path_count 5 \
    -sort_by_slack \
    -format full_clock_expanded \
    -fields {slew capacitance fanout input_pin net} \
    > reports/timing/day8_hold_paths.rpt


# 11. Timing summary

set summary_file "reports/timing/day8_timing_summary.rpt"

# Initialize summary file
set fp [open $summary_file "w"]
puts $fp "DAY 8: PRE-LAYOUT STA SUMMARY"
puts $fp "Technology: SKY130HD TT 25C 1.8V"
puts $fp "Clock period: 10 ns"
puts $fp "Time units: 1ns"
puts $fp "Capacitance units: 1pF"
close $fp

puts "\n========== SETUP TIMING =========="

report_worst_slack -max >> $summary_file
report_wns -max >> $summary_file
report_tns -max >> $summary_file

puts "\n========== HOLD TIMING =========="

report_worst_slack -min >> $summary_file
report_wns -min >> $summary_file
report_tns -min >> $summary_file

puts "\n========== DESIGN RULE CHECKS =========="

report_check_types -violators >> $summary_file
report_check_types -max_slew >> $summary_file
report_check_types -max_fanout >> $summary_file
report_check_types -max_capacitance >> $summary_file

puts "\nDay 8 pre-layout STA completed."
