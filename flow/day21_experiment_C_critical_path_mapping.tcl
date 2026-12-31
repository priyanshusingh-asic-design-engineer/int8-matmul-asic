set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db results/routing/day21_experiment_C_nand4_upsizing.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]
source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5
estimate_parasitics -global_routing

puts "\n========== CRITICAL STARTPOINT =========="

set start_inst [get_cells _69119_]

puts "Instance: [get_full_name $start_inst]"
puts "Cell type: [get_property $start_inst ref_name]"

foreach p [get_pins -of_objects $start_inst] {
    puts "\nPin: [get_full_name $p]"
    puts "Direction: [get_property $p direction]"

    set n [get_nets -of_objects $p]
    puts "Net: [get_full_name $n]"

    if {[get_property $p direction] == "output"} {
        puts "Connected pins: [llength [get_pins -of_objects $n]]"
    }
}

puts "\n========== CRITICAL ENDPOINT =========="

set end_inst [get_cells _68779_]

puts "Instance: [get_full_name $end_inst]"
puts "Cell type: [get_property $end_inst ref_name]"

foreach p [get_pins -of_objects $end_inst] {
    puts "\nPin: [get_full_name $p]"
    puts "Direction: [get_property $p direction]"

    set n [get_nets -of_objects $p]
    puts "Net: [get_full_name $n]"
}

puts "\n========== DETAILED CRITICAL PATH =========="

report_checks \
    -from [get_pins _69119_/Q] \
    -to [get_pins _68779_/D] \
    -path_delay max \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_C_critical_path_detailed.rpt

puts "Saved detailed critical path."

puts "\n========== DIAGNOSTIC COMPLETED =========="
