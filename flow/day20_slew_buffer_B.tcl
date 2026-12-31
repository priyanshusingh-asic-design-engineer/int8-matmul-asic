# ============================================================
# DAY 20: SLEW BUFFER EXPERIMENT B
# Input: Experiment A checkpoint
# Target net: _29771_
# ============================================================

set platform "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform/lef/sky130_fd_sc_hd_merged.lef"
set liberty "$platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set input_odb "results/cts/day20_cts_slew_upsized_A.odb"
set input_sdc "constraints/int8_matmul_accel.sdc"

set output_odb "results/cts/day20_cts_slew_buffer_B.odb"
set output_def "results/cts/day20_cts_slew_buffer_B.def"

file mkdir results/cts
file mkdir reports/cts

# ------------------------------------------------------------
# 1. Load design
# ------------------------------------------------------------

foreach file [list $tech_lef $cell_lef $liberty $input_odb $input_sdc] {
    if {![file exists $file]} {
        error "Missing file: $file"
    }
}

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

read_db $input_odb
read_sdc $input_sdc

set_propagated_clock [get_clocks core_clk]

source "$platform/setRC.tcl"
set_routing_layers -signal met1-met5 -clock met3-met5

estimate_parasitics -placement

# ------------------------------------------------------------
# 2. Pre-insertion timing
# ------------------------------------------------------------

puts "\n========== PRE-INSERTION TIMING =========="

report_worst_slack -max
report_tns -max
report_worst_slack -min
report_tns -min

puts "\n========== ORIGINAL TARGET NET =========="

report_net _29771_

# ------------------------------------------------------------
# 3. Insert one buffer on the target net
# ------------------------------------------------------------

puts "\n========== INSERTING LOCAL BUFFER =========="

set target_net [get_nets -quiet _29771_]
set target_load [get_pins -quiet wire17691/A]

if {[llength $target_net] != 1} {
    error "Target net _29771_ not found or ambiguous"
}

if {[llength $target_load] != 1} {
    error "Target load wire17691/A not found or ambiguous"
}

insert_buffer \
    -buffer_cell sky130_fd_sc_hd__buf_2 \
    -load_pins [list wire17691/A] \
    -location {598 435} \
    -buffer_name day20_slew_buf_29771 \
    -net_name day20_slew_net_29771

set new_buffer [get_cells -quiet *day20_slew_buf_29771*]
set new_net [get_nets -quiet *day20_slew_net_29771*]

puts "\n========== BUFFER INSERTION DIAGNOSTICS =========="
puts "Buffer lookup: $new_buffer"
puts "New net lookup: $new_net"

if {[llength $new_buffer] != 1} {
    puts "Expected buffer instance was not found."
    puts "Cells matching slew-related names:"
    puts [get_cells -quiet *day20_slew*]

    puts "\nOriginal target net after insertion:"
    report_net _29771_

    if {[llength $new_net] > 0} {
        puts "\nNew net after insertion:"
        set new_net_name [get_property $new_net full_name]
        puts "New net full name: $new_net_name"
        report_net $new_net_name
    }

    exit
}

puts "Inserted buffer: [get_property $new_buffer ref_name]"
puts "Buffer instance: [get_property $new_buffer full_name]"

puts "\nOriginal target net after insertion:"
report_net _29771_

puts "\nNew net after insertion:"
set new_net_name [get_property $new_net full_name]
        puts "New net full name: $new_net_name"
        report_net $new_net_name

# ------------------------------------------------------------
# 4. Detailed placement
# ------------------------------------------------------------

puts "\n========== DETAILED PLACEMENT =========="

detailed_placement

# ------------------------------------------------------------
# 5. Re-estimate parasitics
# ------------------------------------------------------------

estimate_parasitics -placement

# ------------------------------------------------------------
# 6. Inspect the split nets
# ------------------------------------------------------------

puts "\n========== ORIGINAL NET AFTER INSERTION =========="

report_net _29771_

puts "\n========== NEW BUFFER OUTPUT NET =========="

report_net $new_net_name

# ------------------------------------------------------------
# 7. Setup timing
# ------------------------------------------------------------

puts "\n========== POST-INSERTION SETUP TIMING =========="

report_worst_slack -max
report_tns -max

report_checks \
    -path_delay max \
    -group_path_count 5 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/cts/day20_slew_B_setup.rpt

# ------------------------------------------------------------
# 8. Hold timing
# ------------------------------------------------------------

puts "\n========== POST-INSERTION HOLD TIMING =========="

report_worst_slack -min
report_tns -min

report_checks \
    -path_delay min \
    -group_path_count 5 \
    -format full_clock_expanded \
    -digits 4 \
    > reports/cts/day20_slew_B_hold.rpt

# ------------------------------------------------------------
# 9. Electrical violations
# ------------------------------------------------------------

puts "\n========== POST-INSERTION SLEW VIOLATIONS =========="

report_check_types \
    -violators \
    -max_slew \
    -verbose \
    -digits 4 \
    > reports/cts/day20_slew_B_electrical.rpt

puts "\n========== FANOUT AND CAPACITANCE VIOLATIONS =========="

report_check_types \
    -violators \
    -max_fanout \
    -max_capacitance

# ------------------------------------------------------------
# 10. Placement legality and area
# ------------------------------------------------------------

puts "\n========== PLACEMENT LEGALITY =========="

check_placement -verbose

puts "\n========== DESIGN AREA =========="

report_design_area

# ------------------------------------------------------------
# 11. Save separate experiment checkpoint
# ------------------------------------------------------------

puts "\n========== SAVING EXPERIMENT B =========="

write_db $output_odb
write_def $output_def

puts "ODB: $output_odb"
puts "DEF: $output_def"

exit
