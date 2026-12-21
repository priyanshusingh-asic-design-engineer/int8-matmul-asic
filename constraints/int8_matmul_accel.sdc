
# ==========================================================
# Design: INT8 Matrix Multiplication Accelerator
# Top module: int8_matmul_accel
# Day 6: Initial Timing Constraints
# ==========================================================

# 1. Clock definition
# Target clock period = 10 ns (100 MHz)

create_clock -name core_clk -period 10.000 [get_ports clk]

# 2. Clock uncertainty
# Initial design assumptions

set_clock_uncertainty -setup 0.200 [get_clocks core_clk]
set_clock_uncertainty -hold  0.050 [get_clocks core_clk]

# 3. Input and output port collections

set input_ports [get_ports {rst_n wr_en wr_target wr_addr[*] wr_data[*] start rd_en rd_addr[*]}]

set output_ports [get_ports {ready busy done rd_data[*] rd_valid}]

# 4. Input delays
# External input arrival-time assumptions

set_input_delay -clock core_clk -max 1.000 $input_ports
set_input_delay -clock core_clk -min 0.100 $input_ports

# 5. Output delays
# External output timing requirements

set_output_delay -clock core_clk -max 1.000 $output_ports
set_output_delay -clock core_clk -min 0.100 $output_ports

# 6. Basic design-rule constraint
# Maximum fanout assumption

set_max_fanout 16 [current_design]

# Provisional maximum transition.
# Confirm the time unit against the chosen Liberty library
# before using this value for implementation.

set_max_transition 0.500 [current_design]
