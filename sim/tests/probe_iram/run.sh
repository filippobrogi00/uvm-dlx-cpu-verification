#!/bin/bash
set -e


# Load Mentor tools (vlib, vcom, vlog, vsim)
shopt -s expand_aliases
source ./sim_colors.inc.sh
source /eda/scripts/init_questa_core_prime

# Clean previous work
if [[ -d "work" ]]; then
    vdel -all work
fi
vlib work
vmap work work

print_green "===== Compiling VHDL IRAM DUT ====="
# vcom -reportprogress 300 -2008 -work work \
#     "$SCRIPT_DIR/a.c-IRAM.vhd"
./compile_iram.sh

print_green "===== Compiling SystemVerilog probe interfaces + testbench ====="
vlog -sv -work work iface.sv tb.sv

print_green "===== Running simulation ====="
vsim -c +acc -do "run -all; quit" work.tbtop
