
# ==========================================================
# Day 8: Compact timing metrics
# Technology: SKY130HD
# ==========================================================

set platform "$::env(FLOW_HOME)/platforms/sky130hd"

read_lef $platform/lef/sky130_fd_sc_hd.tlef
read_lef $platform/lef/sky130_fd_sc_hd_merged.lef

read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog results/synthesis/int8_matmul_accel_sky130hd.v

link_design int8_matmul_accel

read_sdc constraints/int8_matmul_accel.sdc

puts "\n========== TIMING UNITS =========="
report_units

puts "\n========== SETUP METRICS =========="
report_worst_slack -max
report_wns -max
report_tns -max

puts "\n========== HOLD METRICS =========="
report_worst_slack -min
report_wns -min
report_tns -min

puts "\n========== CLOCK INFORMATION =========="
report_clock_min_period

puts "\n========== DAY 8 METRICS COMPLETE =========="
