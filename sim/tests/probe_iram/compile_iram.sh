#!/bin/bash

# Exit on any error
set -e
source ./sim_colors.inc.sh

# Get utilities
shopt -s expand_aliases
source /eda/scripts/init_questa_core_prime # vlib, vcom, vsim

########### VARIABLES ###########
RESULT_PROG="./result.bin.mem"
ASMFILE=$(echo "null.asm" | sed s/[.].*//g)

########### REMOVE PREVIOUS FILES  ###########
rm -f $ASMFILE.bin.*
[ -f $ASMFILE.list ] && rm $ASMFILE.list
[ -f $RESULT_PROG ] && rm $RESULT_PROG

########### ASSEMBLE ###########
print_green "############ ASSEMBLING... ############ "
perl ./assembler.bin/dlxasm.pl -o $ASMFILE.bin -list $ASMFILE.list "$ASMFILE.asm" 2>&1 |
  while IFS= read -r line; do
    case "$line" in
    "Illegal"*) print_red "$line" ;;
    "Last"*) print_blue "$line" ;;
    *) echo "$line" ;;
    esac
  done

########### OUTPUT ASSEMBLY PROGRAM ###########
print_green "############ ASSEMBLY PROGRAM: ############ "
cat $ASMFILE.list

########### CONVERT TO MEMORY FILE ###########
./assembler.bin/conv2memory $ASMFILE.bin > $ASMFILE.bin.mem

########### FIX STRIPPED NOPS ###########
print_green "############ FIXING STRIPPED NOPS: ############ "
bash ./fix_dlx_mem.sh "$ASMFILE.asm" "$ASMFILE.bin.mem"

########### ! UPDATE IRAM FILE DYNAMICALLY BASED ON ASSEMBLY PROGRAM ! ###########
# Escape forward slashes for sed
ASMFILE_NAME=$(printf '%s\n' "$ASMFILE" )
ASMFILE="$ASMFILE_NAME.asm"
MEMFILE="$ASMFILE_NAME.bin.mem"

########### CLEAN COMPILATION FILES ###########
[ -f $ASMFILE.bin.hdr ] && rm $ASMFILE.bin.hdr

##################################
#### COMPILE VHDL & SIMULATE  ####
##################################
print_green "############ IRAM COMPILATION: ############ "
# Create work library
if [[ -d "work" ]]; then
  vdel -all work
fi
vlib work
vmap work work

# Compile all VHDL files (vcom is Questasim's internal compiler)
colorize vcom -reportprogress 300 -2008 -work work a.c-IRAM.vhd

########### CLEAN SIMULATION FILES ###########
[ -f transcript ] && rm transcript
[ -f vsim.wlf ] && rm vsim.wlf

print_green "[Exited compile_iram.sh script]"
