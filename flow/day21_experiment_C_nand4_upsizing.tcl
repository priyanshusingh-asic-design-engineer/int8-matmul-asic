set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# Start from Experiment B.
read_db results/routing/day21_experiment_B_and3_upsizing.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]
source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -global_routing

puts "\n========== EXPERIMENT C: NAND4 UPSIZING =========="

puts "Original NAND4:"
puts [get_property [get_cells _66418_] ref_name]

replace_cell _66418_ sky130_fd_sc_hd__nand4_2

puts "Replacement NAND4:"
puts [get_property [get_cells _66418_] ref_name]

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement
check_placement -verbose

puts "\n========== GLOBAL ROUTING =========="

set_global_routing_layer_adjustment met1-met5 0.1
pin_access

global_route \
    -guide_file results/routing/day21_experiment_C_nand4_upsizing.guide \
    -congestion_iterations 10 \
    -congestion_report_file reports/routing/day21_experiment_C_congestion.rpt \
    -congestion_report_iter_step 5 \
    -use_cugr \
    -verbose

estimate_parasitics -global_routing

puts "\n========== TIMING THROUGH AND3 OUTPUT =========="

report_checks \
    -through [get_pins _66400_/X] \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_C_and3_path.rpt

puts "\n========== TIMING THROUGH NAND4 OUTPUT =========="

report_checks \
    -through [get_pins _66418_/Y] \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_C_nand4_path.rpt

puts "\n========== SETUP TIMING =========="

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/routing/day21_experiment_C_setup.rpt

puts "\n========== HOLD TIMING =========="

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/routing/day21_experiment_C_hold.rpt

puts "\n========== MAX SLEW =========="

report_check_types \
    -max_slew \
    -violators \
    -verbose \
    -max_count 2000 \
    -digits 4 \
    > reports/routing/day21_experiment_C_slew.rpt

puts "\n========== DESIGN AREA =========="

report_design_area

puts "\n========== SAVE EXPERIMENT C =========="

write_db results/routing/day21_experiment_C_nand4_upsizing.odb
write_def results/routing/day21_experiment_C_nand4_upsizing.def

puts "\n========== EXPERIMENT C COMPLETED =========="
