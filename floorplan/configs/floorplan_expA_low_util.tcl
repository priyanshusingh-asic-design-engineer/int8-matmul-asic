# ==========================================================
# DAY 10: INITIAL FLOORPLAN
# Design: INT8 Matrix Multiply Accelerator
# Technology: SKY130HD
# ==========================================================

# 1. Paths and configuration

set DESIGN int8_matmul_accelerator
set PLATFORM /OpenROAD-flow-scripts/flow/platforms/sky130hd

set TECH_LEF "$PLATFORM/lef/sky130_fd_sc_hd.tlef"
set SC_LEF "$PLATFORM/lef/sky130_fd_sc_hd_merged.lef"
set LIB "$PLATFORM/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

set NETLIST results/day8/int8_matmul_accelerator_sta.v
set SDC constraints/int8_matmul_accelerator.sdc

set OUT_DIR results/day11
file mkdir $OUT_DIR

# 2. Verify input files

foreach f [list $TECH_LEF $SC_LEF $LIB $NETLIST $SDC] {
    if {![file exists $f]} {
        error "Required input file not found: $f"
    }
}

# 3. Read technology and libraries

read_lef $TECH_LEF
read_lef $SC_LEF
read_liberty $LIB

# 4. Read and link mapped design

read_verilog $NETLIST
link_design $DESIGN
read_sdc $SDC

puts "DESIGN LINKED SUCCESSFULLY"

report_design_area

# 5. Initialize floorplan

initialize_floorplan \
    -utilization 30 \
    -aspect_ratio 1.0 \
    -core_space 20 \
    -site unithd

puts "FLOORPLAN INITIALIZED"

# 6. Create routing tracks and load RC assumptions

source $PLATFORM/make_tracks.tcl
source $PLATFORM/setRC.tcl

# 7. I/O pin constraints

# Top: clock and computation control
set_io_pin_constraint \
    -pin_names {clk rst_n start} \
    -region top:* \
    -group -order

# Left: matrix write interface
set_io_pin_constraint \
    -pin_names {
        wr_en wr_sel
        wr_addr[0] wr_addr[1] wr_addr[2]
        wr_addr[3] wr_addr[4] wr_addr[5]
        wr_data[0] wr_data[1] wr_data[2] wr_data[3]
        wr_data[4] wr_data[5] wr_data[6] wr_data[7]
    } \
    -region left:* \
    -group -order

# Right: result read interface
set_io_pin_constraint \
    -pin_names {
        rd_en
        rd_addr[0] rd_addr[1] rd_addr[2]
        rd_addr[3] rd_addr[4] rd_addr[5]
    } \
    -region right:* \
    -group -order

# Bottom: status and result outputs
set_io_pin_constraint \
    -pin_names {
        input_ready matrices_loaded busy done
        rd_data[0] rd_data[1] rd_data[2] rd_data[3]
        rd_data[4] rd_data[5] rd_data[6] rd_data[7]
        rd_data[8] rd_data[9] rd_data[10] rd_data[11]
        rd_data[12] rd_data[13] rd_data[14] rd_data[15]
        rd_data[16] rd_data[17] rd_data[18]
        rd_valid result_valid
    } \
    -region bottom:* \
    -group -order

# 8. Place I/O pins

place_pins \
    -hor_layers met3 \
    -ver_layers met2 \
    -corner_avoidance 10 \
    -min_distance 2.0

# 9. Insert tapcells

tapcell \
    -distance 14 \
    -tapcell_master sky130_fd_sc_hd__tapvpwrvgnd_1

# 10. Generate power distribution network

source $PLATFORM/pdn.tcl
pdngen

# 11. Report and save

report_design_area

write_db $OUT_DIR/floorplan_expA_low_util.odb
write_def $OUT_DIR/floorplan_expA_low_util.def
write_sdc $OUT_DIR/floorplan_expA_low_util.sdc

puts "=========================================="
puts "DAY 11 EXPERIMENT A COMPLETED"
puts "=========================================="
