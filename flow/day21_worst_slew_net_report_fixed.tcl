
set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

# Load technology and standard-cell libraries
read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# Load frozen Day 21 global-routing checkpoint
read_db results/routing/day21_global_route.odb
read_sdc constraints/int8_matmul_accel.sdc

# Restore propagated-clock timing
set_propagated_clock [get_clocks core_clk]

# Load SKY130 RC settings and routing-layer information
source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5

# Estimate parasitics from global-routing information
estimate_parasitics -global_routing

puts "\n========== WORST SLEW DRIVER NET REPORT =========="

set worst_driver_pins {
    _68631_/Q
    _68554_/Q
    _70412_/Q
    _70650_/Q
    _70489_/Q
    _68362_/Q
}

foreach pin_name $worst_driver_pins {

    puts "\n============================================"
    puts "DRIVER PIN: $pin_name"

    set pin_obj [get_pins -quiet $pin_name]

    if {[llength $pin_obj] == 0} {
        puts "WARNING: Pin not found."
        continue
    }

    set nets [get_nets -of_objects $pin_obj]

    if {[llength $nets] == 0} {
        puts "WARNING: No connected net found."
        continue
    }

    foreach net_obj $nets {
        set net_name [get_name $net_obj]

        puts "\nCONNECTED NET: $net_name"
        report_net $net_name
    }
}

puts "\n========== NET REPORT COMPLETED =========="

