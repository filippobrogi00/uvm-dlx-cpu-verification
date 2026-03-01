source .synopsys_dc_setup

# Set the libraries
set library WORK
define_design_lib WORK -path work

# Analyze all files
analyze -library WORK -format vhdl ../src/000-pkg-globals.vhd
analyze -library WORK -format vhdl ../src/001-pkg-registerfile.vhd
analyze -library WORK -format vhdl ../src/a.b.a-ALU.vhd
analyze -library WORK -format vhdl ../src/a.b.a.a-generic_shifter.vhd
analyze -library WORK -format vhdl ../src/a.b.b-DRAM.vhd
analyze -library WORK -format vhdl ../src/a.b.c-SignExtender26-32.vhd
analyze -library WORK -format vhdl ../src/a.b.c-UnsignExtender26-32.vhd
analyze -library WORK -format vhdl ../src/a.b.d-MUX.vhd
analyze -library WORK -format vhdl ../src/a.b.e-PC_Add.vhd
analyze -library WORK -format vhdl ../src/a.b.f-RegisterFile.vhd
analyze -library WORK -format vhdl ../src/a.b.g-FlipFlop.vhd
analyze -library WORK -format vhdl ../src/a.b.h-SignExtender16-32.vhd
analyze -library WORK -format vhdl ../src/a.b.i-ZeroComparator.vhd
analyze -library WORK -format vhdl ../src/a.b-DataPath.vhd
analyze -library WORK -format vhdl ../src/a.a-CU_HW.vhd
analyze -library WORK -format vhdl ../src/a.c-IRAM.vhd
analyze -library WORK -format vhdl ../src/a-DLX-lockstep.vhd

# Elaborate architecture
elaborate DLX_lockstep -architecture dlx_rtl -library work
# TODO: Do for Lockstep!

# Synthesis
compile -map_effort high
# compile_ultra


# Write Verilog netlist
write -hierarchy -format verilog -output dlx_lockstep_netlist.v

# Write SDC for delay backannotation
write_sdc dlx_lockstep_constraints.sdc
