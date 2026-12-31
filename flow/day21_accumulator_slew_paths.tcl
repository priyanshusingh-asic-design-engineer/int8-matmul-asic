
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

set worst_instances {
    _68631_
    _68554_
    _70412_
    _70650_
    _70489_
    _68362_
}

foreach inst $worst_instances {

    puts "\n============================================"
    puts "TIMING PATHS FROM: $inst"
    puts "============================================"

    report_instance $inst

    report_checks \
        -from $inst \
        -path_delay max \
        -group_path_count 3 \
        -format full_clock_expanded \
        -fields {capacitance slew fanout input_pin net} \
        -digits 4
}

puts "\n========== ACCUMULATOR PATH ANALYSIS COMPLETED =========="

