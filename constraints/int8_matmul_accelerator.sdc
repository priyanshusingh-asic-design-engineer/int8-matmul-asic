
# =====================================================
# INT8 MATRIX MULTIPLIER ACCELERATOR
# Day 6 - Timing Constraints
# Technology: SKY130HD
# Target frequency: 100 MHz
# Target period: 10 ns
#
# NOTE:
# All timing values below assume the Liberty time
# unit is 1 ns. Verify the library before use.
# =====================================================


# -----------------------------------------------------
# 1. CLOCK DEFINITION
# -----------------------------------------------------

create_clock \
    -name core_clk \
    -period 10.000 \
    [get_ports clk]


# Clock transition assumption
set_clock_transition 0.100 [get_clocks core_clk]


# -----------------------------------------------------
# 2. CLOCK UNCERTAINTY
# -----------------------------------------------------

# Initial setup uncertainty assumption: 0.20 ns
set_clock_uncertainty \
    -setup 0.200 \
    [get_clocks core_clk]

# Initial hold uncertainty assumption: 0.05 ns
set_clock_uncertainty \
    -hold 0.050 \
    [get_clocks core_clk]


# -----------------------------------------------------
# 3. INPUT PORT CONSTRAINTS
# -----------------------------------------------------

# Include synchronous active-low reset.
# Do not declare it false-path: it is sampled
# on the active clock edge in this RTL.

set input_ports [get_ports {
    rst_n
    start
    wr_en
    wr_sel
    wr_addr[*]
    wr_data[*]
    rd_en
    rd_addr[*]
}]


# Maximum input arrival time: 2.0 ns
set_input_delay \
    -clock core_clk \
    -max 2.000 \
    $input_ports


# Minimum input arrival time: 0.2 ns
set_input_delay \
    -clock core_clk \
    -min 0.200 \
    $input_ports


# External input signal transition assumptions
set_input_transition \
    -max 0.100 \
    $input_ports

set_input_transition \
    -min 0.050 \
    $input_ports


# -----------------------------------------------------
# 4. OUTPUT PORT CONSTRAINTS
# -----------------------------------------------------

set output_ports [get_ports {
    input_ready
    matrices_loaded
    busy
    done
    rd_data[*]
    rd_valid
    result_valid
}]


# Maximum output delay: 2.0 ns
set_output_delay \
    -clock core_clk \
    -max 2.000 \
    $output_ports


# Minimum output delay: 0.2 ns
set_output_delay \
    -clock core_clk \
    -min 0.200 \
    $output_ports


# -----------------------------------------------------
# 5. BASIC DESIGN-RULE CONSTRAINTS
# -----------------------------------------------------

# Initial maximum transition limit.
# Verify against the selected library and flow rules.
set_max_transition 0.500 [current_design]


# -----------------------------------------------------
# END OF SDC
# -----------------------------------------------------
