# ============================================================
# DAY 21: CRITICAL PATH DIAGNOSTICS
# Input: Day21 global-routing checkpoint
# Operation: Read-only timing and net analysis
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

read_db results/routing/day21_global_route.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]

source "$platform/setRC.tcl"
set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -global_routing

# ------------------------------------------------------------
# 1. Overall timing
# ------------------------------------------------------------

puts "\n========== GLOBAL ROUTE SETUP SUMMARY =========="
report_worst_slack -max
report_tns -max

puts "\n========== GLOBAL ROUTE HOLD SUMMARY =========="
report_worst_slack -min
report_tns -min

# ------------------------------------------------------------
# 2. Exact worst path
# ------------------------------------------------------------

puts "\n========== EXACT CRITICAL PATH =========="

report_checks \
    -from _69117_ \
    -to _70433_ \
    -path_delay max \
    -format full_clock_expanded \
    -fields {capacitance slew fanout input_pin net} \
    -digits 4

# ------------------------------------------------------------
# 3. Alternative paths to the same endpoint
# ------------------------------------------------------------

puts "\n========== ALTERNATIVE PATHS TO _70433_ =========="

report_checks \
    -to _70433_ \
    -path_delay max \
    -endpoint_path_count 10 \
    -unique_paths_to_endpoint \
    -format full_clock_expanded \
    -fields {capacitance slew fanout input_pin net} \
    -digits 4

# ------------------------------------------------------------
# 4. Critical paths launched from _69117_
# ------------------------------------------------------------

puts "\n========== PATHS FROM _69117_ =========="

report_checks \
    -from _69117_ \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew fanout input_pin net} \
    -digits 4

# ------------------------------------------------------------
# 5. Inspect k_idx distribution nets
# ------------------------------------------------------------

puts "\n========== K_IDX DISTRIBUTION NETS =========="

foreach net {
    {k_idx[0]}
    net20046
    net23098
    net20045
    net20044
    net20043
} {
    puts "\n----- NET: $net -----"
    report_net $net
}

# ------------------------------------------------------------
# 6. Inspect downstream high-fanout nets
# ------------------------------------------------------------

puts "\n========== DOWNSTREAM HIGH-FANOUT NETS =========="

foreach net {
    net18356
    net18355
    net18354
    net18353
    net16743
} {
    puts "\n----- NET: $net -----"
    report_net $net
}

puts "\n========== DIAGNOSTICS COMPLETED =========="

exit
