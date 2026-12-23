set platform "$::env(FLOW_HOME)/platforms/sky130hd"

read_lef $platform/lef/sky130_fd_sc_hd.tlef
read_lef $platform/lef/sky130_fd_sc_hd_merged.lef

read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog results/synthesis/int8_matmul_accel_sky130hd.v

link_design int8_matmul_accel

read_sdc constraints/int8_matmul_accel.sdc

# Examine high-fanout nets
report_net state

# Report the worst path again
report_checks \
    -path_delay max \
    -group_path_count 3 \
    -sort_by_slack \
    -format full_clock_expanded \
    -fields {slew capacitance fanout input_pin net}
