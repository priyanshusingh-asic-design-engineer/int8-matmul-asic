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

puts "\n========== TARGET SLEW PIN =========="

set target_pin [get_pins _66418_/C]

if {[llength $target_pin] != 1} {
    puts "ERROR: Expected exactly one pin named _66418_/C"
    exit 1
}

set target_inst [get_cells -of_objects $target_pin]
set target_net  [get_nets -of_objects $target_pin]

puts "Pin       : [get_full_name $target_pin]"
puts "Direction : [get_property $target_pin direction]"
puts "Instance  : [get_full_name $target_inst]"
puts "Cell type : [get_property $target_inst ref_name]"
puts "Net       : [get_full_name $target_net]"

puts "\n========== NET CONNECTIVITY =========="

set all_net_pins [get_pins -of_objects $target_net]
set driver_pins [get_pins -of_objects $target_net -filter "direction==output"]
set sink_pins   [get_pins -of_objects $target_net -filter "direction==input"]

puts "Total connected pins : [llength $all_net_pins]"
puts "Driver pin count     : [llength $driver_pins]"
puts "Sink pin count       : [llength $sink_pins]"

puts "\n--- Driver pins ---"
foreach p $driver_pins {
    set c [get_cells -of_objects $p]
    puts "Driver: [get_full_name $p] | Cell: [get_property $c ref_name]"
}

puts "\n--- Sink pins ---"
foreach p $sink_pins {
    set c [get_cells -of_objects $p]
    puts "Sink: [get_full_name $p] | Cell: [get_property $c ref_name]"
}

puts "\n========== TIMING PATH TO TARGET PIN =========="

report_checks \
    -to $target_pin \
    -path_delay max \
    -format full_clock_expanded \
    -fields {capacitance slew net fanout} \
    -digits 4 \
    > reports/routing/day21_experiment_A_target_slew_path.rpt

puts "Saved target timing path report."

puts "\n========== ALL MAX-SLEW VIOLATIONS =========="

report_check_types \
    -max_slew \
    -violators \
    -verbose \
    -max_count 2000 \
    -digits 4 \
    > reports/routing/day21_experiment_A_all_slew_violations.rpt

puts "Saved complete max-slew violation report."

puts "\n========== DIAGNOSTIC COMPLETED =========="
