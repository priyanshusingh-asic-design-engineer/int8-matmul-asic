
set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

read_lef $platform_dir/lef/sky130_fd_sc_hd.tlef
read_lef $platform_dir/lef/sky130_fd_sc_hd_merged.lef
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_db results/routing/day21_global_route.odb
read_sdc constraints/int8_matmul_accel.sdc

set_propagated_clock [get_clocks core_clk]

source $platform_dir/setRC.tcl
set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -global_routing

set worst_driver_pins {
    _68631_/Q
    _68554_/Q
    _70412_/Q
    _70650_/Q
    _70489_/Q
    _68362_/Q
}

puts "\n========== WORST SLEW CONNECTIVITY REPORT =========="

foreach pin_name $worst_driver_pins {

    puts "\n============================================"
    puts "DRIVER PIN: $pin_name"

    set pin_obj [get_pins -quiet $pin_name]

    if {[llength $pin_obj] == 0} {
        puts "WARNING: Driver pin not found."
        continue
    }

    set inst_name [lindex [split $pin_name "/"] 0]

    puts "\nDRIVER INSTANCE:"
    report_instance $inst_name

    set nets [get_nets -of_objects $pin_obj]

    foreach net_obj $nets {

        set short_name [get_name $net_obj]
        set full_name [get_full_name $net_obj]

        puts "\nNET SHORT NAME: $short_name"
        puts "NET FULL NAME:  $full_name"

        puts "\nNET OBJECT FULL-NAME REPORT:"
        report_object_full_names $net_obj

        puts "\nCONNECTED PINS:"

        set connected_pins [get_pins -of_objects $net_obj]

        puts "PIN COUNT: [llength $connected_pins]"

        foreach connected_pin $connected_pins {
            set connected_name [get_full_name $connected_pin]

            if {[catch {
                get_property $connected_pin direction
            } pin_direction]} {
                set pin_direction "UNKNOWN"
            }

            puts "$pin_direction : $connected_name"
        }

        puts "\nREPORT_NET USING FULL NAME:"

        if {[catch {
            report_net -digits 4 $full_name
        } net_result]} {
            puts "REPORT_NET ERROR: $net_result"
        }
    }
}

puts "\n========== CONNECTIVITY REPORT COMPLETED =========="

