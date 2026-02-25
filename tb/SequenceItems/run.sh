rm -rf work
source ../../sim/sim_colors.inc.sh
colorize vlog -sv PolicyExample.sv
colorize vsim -c work.toptb -do "run -all; quit"
