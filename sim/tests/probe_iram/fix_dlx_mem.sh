#!/bin/bash
# filepath: /home/ws25.1/STEP4/sim/tests/probe_iram/fix_mem.sh
# Reads the .asm file to find NOP positions, then reconstructs
# the .bin.mem file so it has one line per ASM instruction,
# with 54000000 re-inserted where the compiler stripped NOPs.

set -e

ASMFILE="$1"    # e.g. ./null.asm
MEMFILE="$2"    # e.g. ./null.bin.mem

if [[ -z "$ASMFILE" || -z "$MEMFILE" ]]; then
    echo "Usage: $0 <asm_file> <mem_file>"
    exit 1
fi

# Step 1: Build an array of 'nop' or 'instr' for each line in the ASM file
declare -a asm_types=()
while IFS= read -r line || [[ -n "$line" ]]; do
    # Trim leading/trailing whitespace
    trimmed="$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

    # Skip empty lines and comments
    if [[ -z "$trimmed" || "$trimmed" == \#* ]]; then
        continue
    fi

    # Check if it's a NOP
    lower="$(echo "$trimmed" | tr '[:upper:]' '[:lower:]')"
    if [[ "$lower" == "nop" ]]; then
        asm_types+=("nop")
    else
        asm_types+=("instr")
    fi
done < "$ASMFILE"

# Step 2: Read all non-empty lines from the mem file into an array
declare -a mem_lines=()
while IFS= read -r line || [[ -n "$line" ]]; do
    trimmed="$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    if [[ -n "$trimmed" ]]; then
        mem_lines+=("$trimmed")
    fi
done < "$MEMFILE"

# Step 3: Reconstruct the mem file
# Walk through asm_types; for each 'instr', consume next mem_line;
# for each 'nop', emit 54000000
mem_idx=0
output_lines=()

for type in "${asm_types[@]}"; do
    if [[ "$type" == "nop" ]]; then
        output_lines+=("54000000")
        # If the next mem_line is also 54000000 (the kept NOP), consume it
        if [[ $mem_idx -lt ${#mem_lines[@]} && "${mem_lines[$mem_idx]}" == "54000000" ]]; then
            mem_idx=$((mem_idx + 1))
        fi
    else
        # Non-NOP: consume next mem line
        if [[ $mem_idx -lt ${#mem_lines[@]} ]]; then
            output_lines+=("${mem_lines[$mem_idx]}")
            mem_idx=$((mem_idx + 1))
        else
            echo "ERROR: ran out of mem lines at asm index $type" >&2
            exit 1
        fi
    fi
done

# Step 4: Overwrite the mem file with the fixed version
printf '%s\n' "${output_lines[@]}" > "$MEMFILE"

echo "Fixed $MEMFILE: ${#output_lines[@]} lines (was ${#mem_lines[@]} non-empty lines)"