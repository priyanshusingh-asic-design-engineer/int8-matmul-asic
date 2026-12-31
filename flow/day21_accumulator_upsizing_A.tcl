
set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

# -------------------------------------------------
# 1. Load technology and timing libraries
# -------------------------------------------------

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef

read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# -------------------------------------------------
# 2. Load frozen Day 21 checkpoint
# -------------------------------------------------

read_db results/routing/day21_global_route.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]

source $platform_dir/setRC.tcl

set_routing_layers -signal met1-met5 -clock met3-met5

# -------------------------------------------------
# 3. Establish original routing parasitics
# -------------------------------------------------

estimate_parasitics -global_routing

# -------------------------------------------------
# 4. Selective sequential-cell upsizing
# -------------------------------------------------

puts "\n========== EXPERIMENT A: CELL REPLACEMENT =========="

replace_cell _68631_ sky130_fd_sc_hd__dfxtp_2
replace_cell _68554_ sky130_fd_sc_hd__dfxtp_2
replace_cell _70412_ sky130_fd_sc_hd__dfxtp_2
replace_cell _70650_ sky130_fd_sc_hd__dfxtp_2
replace_cell _70489_ sky130_fd_sc_hd__dfxtp_2
replace_cell _68362_ sky130_fd_sc_hd__dfxtp_2

# -------------------------------------------------
# 5. Verify replacements
# -------------------------------------------------

set upsized_instances {
    _68631_
    _68554_
    _70412_
    _70650_
    _70489_
    _68362_
}

foreach inst $upsized_instances {
    puts "\nVERIFY INSTANCE: $inst"
    report_instance $inst
}

# -------------------------------------------------
# 6. Legalize placement
# -------------------------------------------------

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement

check_placement -verbose

# -------------------------------------------------
# 7. Global routing
# -------------------------------------------------

puts "\n========== GLOBAL ROUTING =========="

set_global_routing_layer_adjustment met1-met5 0.1

pin_access

global_route \
    -guide_file results/routing/day21_accumulator_upsizing_A.guide \
    -congestion_iterations 10 \
    -congestion_report_file reports/routing/day21_accumulator_upsizing_A_congestion.rpt \
    -congestion_report_iter_step 5 \
    -use_cugr \
    -verbose

# -------------------------------------------------
# 8. Estimate global-routing parasitics
# -------------------------------------------------

estimate_parasitics -global_routing

# -------------------------------------------------
# 9. Timing and electrical validation
# -------------------------------------------------

puts "\n========== SETUP TIMING =========="

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4

puts "\n========== HOLD TIMING =========="

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4

puts "\n========== MAX SLEW CHECK =========="

report_check_types -max_slew

puts "\n========== DESIGN AREA =========="

report_design_area

# -------------------------------------------------
# 10. Save independent experimental checkpoint
# -------------------------------------------------

write_db results/routing/day21_accumulator_upsizing_A.odb

write_def results/routing/day21_accumulator_upsizing_A.def

puts "\n========== EXPERIMENT A COMPLETED =========="

