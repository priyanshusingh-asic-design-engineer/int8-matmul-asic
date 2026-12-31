# ============================================================
# DAY 20: SLEW VIOLATION NET AND DRIVER ANALYSIS
# Input: Frozen Day20 setup-repaired checkpoint
# Read-only diagnostic
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

read_lef "$platform/lef/sky130_fd_sc_hd.tlef"
read_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
read_liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

read_db results/cts/day20_cts_setup_repaired.odb
read_sdc constraints/int8_matmul_accel.sdc

source "$platform/setRC.tcl"

set_routing_layers -signal met1-met5 -clock met3-met5
set_propagated_clock [get_clocks core_clk]

estimate_parasitics -placement

set violating_pins {
    wire17876/A
    _66478_/Y
    _66633_/Y
    _66660_/A2
    _59809_/A
    _59752_/A1
    _59750_/Y
    wire17691/A
    _66603_/Y
    _62604_/A1
    _62572_/A2
    _62603_/A1
    _62571_/Y
    _66508_/A
    _66493_/Y
    wire17521/A
    _66740_/Y
    _54862_/A1
    _35000_/A1
    _47731_/A1
    _54890_/A1
    _34999_/A1
    _54797_/A1
    _54833_/A1
    _34997_/X
    _41017_/A
    _41018_/A
    _44492_/B
    _44419_/B
    _43466_/B
    _44295_/A1
    _44491_/B
    _41014_/Y
}

set seen_nets {}

set output_file "reports/cts/day20_slew_net_debug.rpt"
set report_handle [open $output_file w]

foreach pin_name $violating_pins {

    set pin [get_pins -quiet $pin_name]

    puts $report_handle "\n============================================"
    puts $report_handle "VIOLATING PIN: $pin_name"
    puts $report_handle "============================================"

    if {[llength $pin] == 0} {
        puts $report_handle "PIN NOT FOUND"
        continue
    }

    set inst [get_cells -of_objects $pin]
    set net [get_nets -of_objects $pin]

    puts $report_handle "Pin full name: [get_property $pin full_name]"
    puts $report_handle "Pin direction: [get_property $pin direction]"

    if {[llength $inst] > 0} {
        puts $report_handle "Cell instance: [get_property $inst full_name]"
        puts $report_handle "Cell master:   [get_property $inst ref_name]"
    }

    if {[catch {get_property $pin slew_max_rise} rise_slew]} {
        set rise_slew "unavailable"
    }

    if {[catch {get_property $pin slew_max_fall} fall_slew]} {
        set fall_slew "unavailable"
    }

    puts $report_handle "Max rise slew: $rise_slew"
    puts $report_handle "Max fall slew: $fall_slew"

    if {[llength $net] == 0} {
        puts $report_handle "NO CONNECTED NET"
        continue
    }

    set net_name [get_property $net name]

    puts $report_handle "Connected net: $net_name"

    # Report each unique net only once.
    if {[lsearch -exact $seen_nets $net_name] >= 0} {
        puts $report_handle "Net connectivity already reported above."
        continue
    }

    lappend seen_nets $net_name

    set net_pins [get_pins -of_objects $net]
    set drivers [get_pins -of_objects $net -filter "direction==output"]
    set sinks [get_pins -of_objects $net -filter "direction==input"]

    puts $report_handle "Total connected pins: [llength $net_pins]"
    puts $report_handle "Driver count:         [llength $drivers]"
    puts $report_handle "Sink count:           [llength $sinks]"

    puts $report_handle "\nDRIVER INFORMATION:"

    foreach driver $drivers {
        set driver_cell [get_cells -of_objects $driver]

        puts $report_handle "  Driver pin: [get_property $driver full_name]"

        if {[llength $driver_cell] > 0} {
            puts $report_handle "  Driver master: [get_property $driver_cell ref_name]"
        }
    }

    puts $report_handle "\nCONNECTED NET REPORT:"
    close $report_handle

    # report_net writes its report to the OpenROAD output stream.
    report_net $net_name

    set report_handle [open $output_file a]
}

close $report_handle

puts "\nSlew diagnostic report saved to $output_file"

exit
