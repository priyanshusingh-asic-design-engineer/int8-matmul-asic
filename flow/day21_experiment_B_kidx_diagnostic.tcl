set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db results/routing/day21_experiment_B_and3_upsizing.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]
source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5
estimate_parasitics -global_routing

puts "\n========== K_IDX[2] DRIVER =========="

set start_pin [get_pins _69119_/Q]
set start_net [get_nets -of_objects $start_pin]

puts "Start pin: [get_full_name $start_pin]"
puts "Net: [get_full_name $start_net]"
puts "Connected pin count: [llength [get_pins -of_objects $start_net]]"

puts "\n========== DIRECT LOADS =========="

foreach p [get_pins -of_objects $start_net] {
    if {[get_full_name $p] ne "_69119_/Q"} {
        set inst [get_cells -of_objects $p]
        puts "Load pin: [get_full_name $p]"
        puts "Cell type: [get_property $inst ref_name]"
    }
}

puts "\n========== CRITICAL PATH =========="

report_checks \
    -from [get_pins _69119_/Q] \
    -to [get_pins _68779_/D] \
    -path_delay max \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_B_kidx_critical_path.rpt

puts "Saved detailed critical path."

puts "\n========== OTHER PATHS FROM K_IDX[2] =========="

report_checks \
    -from [get_pins _69119_/Q] \
    -path_delay max \
    -group_path_count 10 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/routing/day21_experiment_B_kidx_all_paths.rpt

puts "Saved additional paths."

puts "\n========== DIAGNOSTIC COMPLETED =========="
