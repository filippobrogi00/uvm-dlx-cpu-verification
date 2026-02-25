# =============================================================================
# vsim_run_sim_lockstep.do
# TB entity  : DLX_lockstep_TB
# DUT label  : DUT
# =============================================================================

# Testbench signals
add wave -divider {======= Testbench =======}
add wave sim:/DLX_lockstep_TB/tb_phase
add wave sim:/DLX_lockstep_TB/nRst
add wave sim:/DLX_lockstep_TB/Clk

# Mismatch flag (top-level lockstep output)
add wave -divider {======= Lockstep =======}
add wave -color red sim:/DLX_lockstep_TB/MismatchFlag

# DEBUG Signals
add wave -divider {======= Debug =======}
add wave -radix hex -color blue sim:/DLX_lockstep_TB/DUT/IRAM_I/Dout
add wave -radix hex -color blue sim:/DLX_lockstep_TB/DUT/CU_I/ALU_OPCODE
add wave -radix dec -color blue sim:/DLX_lockstep_TB/DUT/ALU_OUT_main

# IRAM signals
add wave -divider {======= IRAM =======}
add wave -radix hex -color green sim:/DLX_lockstep_TB/DUT/IRAM_I/Addr
add wave -radix hex -color blue  sim:/DLX_lockstep_TB/DUT/IRAM_I/Dout

# DRAM signals
add wave -divider {======= DRAM =======}
add wave -radix hex -color purple sim:/DLX_lockstep_TB/DUT/DRAM_I/DRAM_RE
add wave -radix hex -color purple sim:/DLX_lockstep_TB/DUT/DRAM_I/DRAM_WE
add wave -radix hex -color green  sim:/DLX_lockstep_TB/DUT/DRAM_I/DataIN
add wave -radix hex -color green  sim:/DLX_lockstep_TB/DUT/DRAM_I/ADDR
add wave -radix hex -color blue   sim:/DLX_lockstep_TB/DUT/DRAM_I/Dout

# DLX internal PC and IR signals
add wave -divider {======= Internal DLX Signals =======}
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/IR
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/PC
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/PC_to_IRAM

# Control Unit signals
add wave -divider {=============================}
add wave -divider {======= CU/DP Signals =======}
add wave -divider {=============================}
add wave -radix hex sim:/DLX_lockstep_TB/DUT/CU_I/IR_IN
add wave -divider {======= STAGE 1 =======}
add wave -radix hex -color green  sim:/DLX_lockstep_TB/DUT/CU_I/IR_LATCH_EN
add wave -radix hex -color green  sim:/DLX_lockstep_TB/DUT/CU_I/NPC_LATCH_EN
add wave -divider {======= STAGE 2 =======}
add wave -radix hex -color blue   sim:/DLX_lockstep_TB/DUT/CU_I/RegA_LATCH_EN
add wave -radix hex -color blue   sim:/DLX_lockstep_TB/DUT/CU_I/RegIMM_LATCH_EN
add wave -radix hex -color blue   sim:/DLX_lockstep_TB/DUT/CU_I/JAL_EN
add wave -divider {======= STAGE 3 =======}
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/MUXA_SEL
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/MUXB_SEL
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/ALU_OUTREG_EN
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/EQ_COND
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/JMP
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/EQZ_NEQZ
add wave -radix hex -color red    sim:/DLX_lockstep_TB/DUT/CU_I/ALU_OPCODE
add wave -divider {======= STAGE 4 =======}
add wave -radix hex -color yellow sim:/DLX_lockstep_TB/DUT/CU_I/DRAM_WE
add wave -radix hex -color yellow sim:/DLX_lockstep_TB/DUT/CU_I/LMD_LATCH_EN
add wave -radix hex -color yellow sim:/DLX_lockstep_TB/DUT/CU_I/JUMP_EN
add wave -radix hex -color yellow sim:/DLX_lockstep_TB/DUT/CU_I/PC_LATCH_EN
add wave -divider {======= STAGE 5 =======}
add wave -radix hex -color purple sim:/DLX_lockstep_TB/DUT/CU_I/WB_MUX_SEL
add wave -radix hex -color purple sim:/DLX_lockstep_TB/DUT/CU_I/RF_WE

# ---------------------------------------------------------------------------
# Lockstep comparison signals
# ---------------------------------------------------------------------------

# Main datapath outputs
add wave -divider {======= Main Datapath Outputs =======}
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/ALU_OUT_main
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/PC_BUS
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/DRAM_ADDR_main
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/DRAM_DATA_main

# Delayed main outputs (comparator LHS)
add wave -divider {======= Delayed Main (comparator LHS) =======}
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/d_ALU_OUT_main
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/d_PC_BUS_main
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/d_DRAM_ADDR_main
add wave -radix hex -color cyan   sim:/DLX_lockstep_TB/DUT/d_DRAM_DATA_main

# Shadow datapath outputs (comparator RHS)
add wave -divider {======= Shadow Datapath Outputs (comparator RHS) =======}
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/ALU_OUT_shadow
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/PC_BUS_shadow
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/DRAM_ADDR_shadow
add wave -radix hex -color orange sim:/DLX_lockstep_TB/DUT/DRAM_DATA_shadow

# Delayed inputs to shadow (verify 1-cycle offset)
add wave -divider {======= Shadow Delayed Inputs =======}
add wave -radix hex -color violet sim:/DLX_lockstep_TB/DUT/d_PC
add wave -radix hex -color violet sim:/DLX_lockstep_TB/DUT/d_IR
add wave -radix hex -color violet sim:/DLX_lockstep_TB/DUT/d_DRAM_OUT

# Run the simulation
run $RUN_TIME
quit

