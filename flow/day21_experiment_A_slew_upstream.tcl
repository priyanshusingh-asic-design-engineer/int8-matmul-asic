set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db results/routing/day21_accumulator_upsizing_A.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]
source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5
estimate_parasitics -global_routing

puts "\n========== AND3 DRIVER INPUTS =========="

set driver_inst [get_cells _66400_]
set input_pins [get_pins -of_objects $driver_inst \
    -filter "direction==input"]

foreach p $input_pins {
    set n [get_nets -of_objects $p]

    puts "\nInput pin : [get_full_name $p]"
    puts "Input net : [get_full_name $n]"

    set upstream_drivers [get_pins -of_objects $n \
        -filter "direction==output"]

    foreach d $upstream_drivers {
        set c [get_cells -of_objects $d]
        puts "Driven by : [get_full_name $d]"
        puts "Cell type : [get_property $c ref_name]"
    }
}

puts "\n========== PATHS THROUGH NAND4 INPUT =========="

set target_pin [get_pins _66418_/C]

report_checks \
    -through $target_pin \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_A_path_through_nand4.rpt

puts "Saved NAND4 path report."

puts "\n========== PATHS THROUGH AND3 OUTPUT =========="

set driver_pin [get_pins _66400_/X]

report_checks \
    -through $driver_pin \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_A_path_through_and3.rpt

puts "Saved AND3 path report."

puts "\n========== DIAGNOSTIC COMPLETED =========="
