set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# Start from Experiment A. Do not modify its saved checkpoint.
read_db results/routing/day21_accumulator_upsizing_A.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]
source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -global_routing

puts "\n========== EXPERIMENT B: AND3 UPSIZING =========="

puts "Original cell:"
puts [get_property [get_cells _66400_] ref_name]

# Replace only the identified weak AND3 cell.
replace_cell _66400_ sky130_fd_sc_hd__and3_2

puts "Replacement cell:"
puts [get_property [get_cells _66400_] ref_name]

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement
check_placement -verbose

puts "\n========== GLOBAL ROUTING =========="

set_global_routing_layer_adjustment met1-met5 0.1
pin_access

global_route \
    -guide_file results/routing/day21_experiment_B_and3_upsizing.guide \
    -congestion_iterations 10 \
    -congestion_report_file reports/routing/day21_experiment_B_congestion.rpt \
    -congestion_report_iter_step 5 \
    -use_cugr \
    -verbose

estimate_parasitics -global_routing

puts "\n========== TIMING THROUGH AND3 =========="

report_checks \
    -through [get_pins _66400_/X] \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_B_and3_path.rpt

puts "\n========== SETUP TIMING =========="

report_checks \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/routing/day21_experiment_B_setup.rpt

puts "\n========== HOLD TIMING =========="

report_checks \
    -path_delay min \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/routing/day21_experiment_B_hold.rpt

puts "\n========== MAX SLEW =========="

report_check_types \
    -max_slew \
    -violators \
    -verbose \
    -max_count 2000 \
    -digits 4 \
    > reports/routing/day21_experiment_B_slew.rpt

puts "\n========== DESIGN AREA =========="

report_design_area

puts "\n========== SAVE EXPERIMENT B =========="

write_db results/routing/day21_experiment_B_and3_upsizing.odb
write_def results/routing/day21_experiment_B_and3_upsizing.def

puts "\n========== EXPERIMENT B COMPLETED =========="
