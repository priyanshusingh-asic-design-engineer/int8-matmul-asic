
# ==========================================================
# DAY 8: PRE-LAYOUT STATIC TIMING ANALYSIS
# OpenSTA 2.0.17
# ==========================================================

set LIBERTY "$env(HOME)/eda/OpenROAD-flow-scripts/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set NETLIST "results/day8/int8_matmul_accelerator_sta.v"

set SDC_FILE "constraints/int8_matmul_accelerator.sdc"

# 1. Read Liberty
puts "\n===== READING SKY130HD LIBERTY ====="
read_liberty $LIBERTY

# 2. Read mapped netlist
puts "\n===== READING MAPPED NETLIST ====="
read_verilog $NETLIST

# 3. Link top-level design
puts "\n===== LINKING DESIGN ====="
link_design int8_matmul_accelerator

# 4. Read SDC
puts "\n===== READING SDC ====="
read_sdc $SDC_FILE

# 5. Clock information
puts "\n===== CLOCK PROPERTIES ====="
report_clock_properties [get_clocks core_clk]


# 6. Setup timing paths
puts "\n===== SETUP PATHS ====="

report_checks \
    -path_delay max \
    -group_count 5 \
    -format full_clock_expanded \
    -fields {slew capacitance input_pin net} \
    -digits 3 > reports/day8/setup_paths.rpt

# 7. Hold timing paths
puts "\n===== HOLD PATHS ====="

report_checks \
    -path_delay min \
    -group_count 5 \
    -format full_clock_expanded \
    -fields {slew capacitance input_pin net} \
    -digits 3 > reports/day8/hold_paths.rpt

# 8. Worst slack
puts "\n===== WORST SLACK ====="

report_worst_slack -digits 3 \
    > reports/day8/worst_slack.rpt

# 9. WNS and TNS
puts "\n===== WNS ====="

report_wns -digits 3 \
    > reports/day8/wns.rpt

puts "\n===== TNS ====="

report_tns -digits 3 \
    > reports/day8/tns.rpt

# 10. Maximum transition violations
puts "\n===== MAXIMUM TRANSITION VIOLATIONS ====="

report_check_types -max_transition -all_violators -digits 3 \
    > reports/day8/max_transition_violations.rpt

puts "\n===== DAY 8 STA COMPLETED ====="
