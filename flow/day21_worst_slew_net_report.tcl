
# Load the Day 21 global-route checkpoint and timing environment.
# This diagnostic script makes no changes to the checkpoint.
source flow/day21_critical_path_diagnostic.tcl

puts "\n========== WORST SLEW DRIVER NETS =========="

set worst_driver_pins {
    _68631_/Q
    _68554_/Q
    _70412_/Q
    _70650_/Q
    _70489_/Q
    _68362_/Q
}

foreach pin_name $worst_driver_pins {

    puts "\n--------------------------------------------"
    puts "DRIVER PIN: $pin_name"

    set pin_obj [get_pins -quiet $pin_name]

    if {[llength $pin_obj] == 0} {
        puts "WARNING: Pin not found."
        continue
    }

    set inst_name [lindex [split $pin_name "/"] 0]

    puts "\nINSTANCE INFORMATION:"
    report_instance $inst_name

    set nets [get_nets -of_objects $pin_obj]

    if {[llength $nets] == 0} {
        puts "WARNING: No connected net found."
        continue
    }

    foreach net_obj $nets {
        set net_name [get_name $net_obj]

        puts "\nCONNECTED NET: $net_name"
        report_net -digits 4 $net_name
    }
}

puts "\n========== END OF WORST SLEW NET REPORT =========="

