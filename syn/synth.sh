# Seteldo
source "/eda/scripts/init_amsv"
# Setinnovus
source "/eda/scripts/init_cadence_2020-21"
# Setmentor
source "/eda/scripts/init_questa_core_prime"
# Setsynopsys
source "/eda/scripts/init_design_vision"


source /home/ws25.1/.bashrc
source /home/ws25.1/.bash_profile
shopt -s expand_aliases
setmentor
setsynopsys

BASE_DIR="../"
SRC_DIR="../src"
DLX_PROGRAM_DIR="$SRC_DIR/programs"

source ../sim/sim_colors.inc.sh

# Compiles the program, passed as argument, to be run on the DLX CPU.
# @param $1 : Program to compile.
compile_dlx_program() {
  ########### VARIABLES ###########
  DLX_IRAM_FILE="$SRC_DIR/a.c-IRAM.vhd"               # from programs dir
  DLX_ASMFILE=$(echo $1 | sed s/[.].*//g)
  DLX_RESULT_PROG="${DLX_PROGRAM_DIR}/${DLX_ASMFILE}.bin.mem" # from programs dir

  ########### REMOVE PREVIOUS FILES  ###########
  cd $DLX_PROGRAM_DIR
  rm -f $DLX_ASMFILE.bin.*
  [ -f $DLX_ASMFILE.list ] && rm $DLX_ASMFILE.list
  [ -f $DLX_RESULT_PROG ] && rm $DLX_RESULT_PROG

  ########### ASSEMBLE ###########
  perl ../assembler.bin/dlxasm.pl -o $DLX_ASMFILE.bin -list $DLX_ASMFILE.list "./$1" 2>&1 |
  while IFS= read -r line; do
    case "$line" in
    "Illegal"*) print_red "$line" ;;
    "Last"*) print_blue "$line" ;;
    *) echo "$line" ;;
    esac
  done

  ########### OUTPUT ASSEMBLY PROGRAM ###########
  print_green "############ ASSEMBLY PROGRAM: ############ "
  cat $DLX_ASMFILE.list

  ########### CONVERT TO MEMORY FILE ###########
  ../assembler.bin/conv2memory $DLX_ASMFILE.bin >$DLX_ASMFILE.bin.mem

  ########### ! UPDATE IRAM FILE DYNAMICALLY BASED ON ASSEMBLY PROGRAM ! ###########
  # Escape forward slashes for sed
  DLX_ASMFILE_NAME=$(printf '%s\n' "$DLX_ASMFILE" )
  DLX_ASMFILE="$DLX_ASMFILE_NAME.asm"
  DLX_ASMFILE_LINE_COUNT=$(wc -l $DLX_ASMFILE | sed --regexp-extended 's/([0-9]+).*/\1/g')
  MEMFILE="$DLX_ASMFILE_NAME.bin.mem"
  MEMFILE_LINE_COUNT=$(wc -l $MEMFILE | sed --regexp-extended 's/([0-9]+).*/\1/g')

  # Update FILENAME_BASIC and FILENAME_MEM_BASIC at runtime
  cd -
  sed -i "s#^\(\s*constant\s\+FILENAME_ASM_BASIC\s*:\s*string\s*:=\s*\)\".*\";#\1\"$DLX_PROGRAM_DIR/$DLX_ASMFILE\";#" "$DLX_IRAM_FILE"
  sed -i "s#^\(\s*constant\s\+FILENAME_ASM_BASIC_LENGTH\s*:\s*integer\s*:=\s*\).*;#\1$DLX_ASMFILE_LINE_COUNT;#" "$DLX_IRAM_FILE"
  sed -i "s#^\(\s*constant\s\+FILENAME_MEM_BASIC\s*:\s*string\s*:=\s*\)\".*\";#\1\"$DLX_PROGRAM_DIR/$MEMFILE\";#" "$DLX_IRAM_FILE"
  sed -i "s#^\(\s*constant\s\+FILENAME_MEM_BASIC_LENGTH\s*:\s*integer\s*:=\s*\).*;#\1$MEMFILE_LINE_COUNT;#" "$DLX_IRAM_FILE"

  ########### CLEAN COMPILATION FILES ###########
  cd $DLX_PROGRAM_DIR
  [ -f $DLX_ASMFILE.bin.hdr ] && rm $DLX_ASMFILE.bin.hdr

  # Go back to old dir before continuing
  cd -
}

compile_dlx_program test.asm

###### COMPILATION ######
vcom -reportprogress 300 -2008 -work work -autoorder $SRC_DIR/*.vhd

dc_shell-xg-t -f synthesis.tcl
