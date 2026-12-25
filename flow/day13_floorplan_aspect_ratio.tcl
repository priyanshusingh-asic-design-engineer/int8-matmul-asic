
# ============================================================
# DAY 10: INITIAL FLOORPLAN
# Design: INT8 Matrix Multiplication Accelerator
# Platform: SKY130HD
# Tool: OpenROAD
# ============================================================

# ------------------------------------------------------------
# 1. Define paths
# ------------------------------------------------------------

set platform_dir "/OpenROAD-flow-scripts/flow/platforms/sky130hd"

set tech_lef "$platform_dir/lef/sky130_fd_sc_hd.tlef"
set cell_lef "$platform_dir/lef/sky130_fd_sc_hd_merged.lef"

set liberty "$platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set netlist "results/synthesis/int8_matmul_accel_sky130hd.v"
set sdc "constraints/int8_matmul_accel.sdc"

set def_file "results/floorplan/day13_floorplan_aspect_ratio.def"
set db_file "results/floorplan/day13_floorplan_aspect_ratio.odb"
set pin_file "results/floorplan/day13_pin_placement.tcl"

# ------------------------------------------------------------
# 2. Load technology and cell libraries
# ------------------------------------------------------------

puts "\n========== LOADING SKY130HD TECHNOLOGY =========="

read_lef $tech_lef
read_lef $cell_lef
read_liberty $liberty

# ------------------------------------------------------------
# 3. Load synthesized design
# ------------------------------------------------------------

puts "\n========== LOADING SYNTHESIZED NETLIST =========="

read_verilog $netlist

link_design int8_matmul_accel

read_sdc $sdc

# ------------------------------------------------------------
# 4. Initial floorplan configuration
# ------------------------------------------------------------

puts "\n========== INITIALIZING FLOORPLAN =========="

set target_utilization 40
set aspect_ratio 0.75
set core_margin 10

initialize_floorplan \
    -utilization $target_utilization \
    -aspect_ratio $aspect_ratio \
    -core_space [list $core_margin $core_margin \
                      $core_margin $core_margin] \
    -site unithd

# ------------------------------------------------------------
# 5. Generate routing tracks
# ------------------------------------------------------------

puts "\n========== GENERATING ROUTING TRACKS =========="

if {[file exists "$platform_dir/make_tracks.tcl"]} {
    source "$platform_dir/make_tracks.tcl"
} else {
    make_tracks
}

# ------------------------------------------------------------
# 6. Configure routing layer range
# ------------------------------------------------------------

puts "\n========== CONFIGURING ROUTING LAYERS =========="

set_routing_layers -signal met1-met5

# ------------------------------------------------------------
# 7. Define I/O pin groups
# ------------------------------------------------------------

puts "\n========== DEFINING I/O PIN CONSTRAINTS =========="

# Matrix write interface: left edge
set write_pins [list wr_en wr_target]

for {set i 0} {$i < 6} {incr i} {
    lappend write_pins [format {wr_addr[%d]} $i]
}

for {set i 0} {$i < 8} {incr i} {
    lappend write_pins [format {wr_data[%d]} $i]
}

# Matrix read interface: right edge
set read_pins [list rd_en]

for {set i 0} {$i < 6} {incr i} {
    lappend read_pins [format {rd_addr[%d]} $i]
}

for {set i 0} {$i < 32} {incr i} {
    lappend read_pins [format {rd_data[%d]} $i]
}

lappend read_pins rd_valid

# Clock and control/status interface: top edge
set control_pins [list clk rst_n start ready busy done]

puts "Write pins:   [llength $write_pins]"
puts "Read pins:    [llength $read_pins]"
puts "Control pins: [llength $control_pins]"

# ------------------------------------------------------------
# 8. Assign pins to die edges
# ------------------------------------------------------------

set_io_pin_constraint \
    -pin_names $write_pins \
    -region left:* \
    -group -order

set_io_pin_constraint \
    -pin_names $read_pins \
    -region right:* \
    -group -order

set_io_pin_constraint \
    -pin_names $control_pins \
    -region top:* \
    -group -order

# ------------------------------------------------------------
# 9. Perform I/O pin placement
# ------------------------------------------------------------

puts "\n========== PLACING I/O PINS =========="

place_pins \
    -hor_layers met3 \
    -ver_layers met2 \
    -corner_avoidance 5 \
    -min_distance 2 \
    -write_pin_placement $pin_file

# ------------------------------------------------------------
# 10. Report floorplan area
# ------------------------------------------------------------

puts "\n========== FLOORPLAN AREA REPORT =========="

report_design_area

# ------------------------------------------------------------
# 11. Save floorplan database and DEF
# ------------------------------------------------------------

puts "\n========== SAVING FLOORPLAN =========="

write_def $def_file
write_db $db_file

puts "\n========== DAY 13 ASPECT RATIO FLOORPLAN COMPLETE =========="

puts "DEF: $def_file"
puts "ODB: $db_file"
puts "Pin placement: $pin_file"
