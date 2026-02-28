vlog -sv dut.sv iface.sv tb.sv
vsim -c work.toptb -do "run -all; quit"