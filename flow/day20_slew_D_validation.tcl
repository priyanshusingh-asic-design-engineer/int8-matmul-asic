# ============================================================
# DAY 20: FINAL POST-CTS TIMING VALIDATION
# Platform: SKY130HD
# Input: Experiment B - locally buffered checkpoint
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

read_db results/cts/day20_cts_slew_buffer_D.odb
read_sdc constraints/int8_matmul_accel.sdc

source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5
set_propagated_clock [get_clocks core_clk]

estimate_parasitics -placement

puts "\n========== FINAL SETUP TIMING =========="
report_worst_slack -max
report_tns -max

puts "\n========== FINAL HOLD TIMING =========="
report_worst_slack -min
report_tns -min

puts "\n========== CLOCK SKEW =========="
report_clock_skew -setup -digits 4
report_clock_skew -hold -digits 4

puts "\n========== WORST SETUP PATHS =========="
report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew fanout net} \
    > reports/cts/day20_slew_D_validation_setup_paths.rpt

puts "\n========== WORST HOLD PATHS =========="
report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew fanout net} \
    > reports/cts/day20_slew_D_validation_hold_paths.rpt

puts "\n========== ELECTRICAL VIOLATIONS =========="
report_check_types -violators \
    -max_slew -max_fanout -max_capacitance

puts "\n========== PLACEMENT LEGALITY =========="
check_placement -verbose

puts "\n========== DESIGN AREA =========="
report_design_area

exit
