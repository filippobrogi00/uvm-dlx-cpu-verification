#include <stdbool.h>
#include <stdint.h>
#include "cpu_model.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

// Create CPU instance
void* cpu_create() {
    cpu_t* cpu = (cpu_t*)malloc(sizeof(cpu_t));
    memset(cpu, 0, sizeof(cpu_t));
    return (void*)cpu;
}

// Reset CPU
void cpu_reset(void* handle) {
    cpu_t* cpu = (cpu_t*)handle;
    cpu->pc = 0;
    memset(cpu->regs, 0, sizeof(cpu->regs));
}

// Load instruction into memory
void cpu_load_instr(void* handle, int addr, uint32_t instr) {
    cpu_t* cpu = (cpu_t*)handle;
    cpu->IRAM[addr] = instr;                            // Or addr/4
}

// This is a pipelined processor
// IF -> ID -> EX -> MEM -> WB

// Fetch instruction
// Returns instr and nextPc
pipeFetch_t *instruction_fetch(void *handle) {
        cpu_t *cpu = (cpu_t*) handle;
        pipeFetch_t *pipeFetch;
        pipeFetch = (pipeFetch_t*)malloc(sizeof(pipeFetch_t));
        if(pipeFetch == NULL){
                fprintf(stderr, "Failed to allocate memory for pipeFetch");
                return NULL;
        }
        pipeFetch->instr = cpu->IRAM[cpu->pc];
        pipeFetch->nextPC = cpu->pc+1;
        // In this implementation is ok to add 1 and not 4 since
        // we're grouping the PC as group of 4 bytes
        return pipeFetch;
}

// Decode instruction
// Will works as control unit too
// Returns control useful for next pipes too
pipeDecode_t* instruction_decode(void *handle, pipeFetch_t pipeFetch) {
        cpu_t *cpu = (cpu_t*)handle;
        pipeDecode_t *pipeDecode;
        uint32_t instr = pipeFetch.instr;
        uint32_t nextPC  = pipeFetch.nextPC;
        uint32_t opcode;
        uint16_t func;
        uint8_t  rd              = 0;
        uint8_t  rs1     = 0;
        uint8_t  rs2     = 0;
        uint32_t rs1_val = 0;
        uint32_t rs2_val = 0;
        uint32_t imm     = 0;

        // Controls
        uint16_t                ALU_opcode   = FUNC_NOP;
        jump_t                  jmp_eqz_neqz = nop;
        bool                    writeRF          = false;
        bool                    writeMem         = false;
        bool                    readMem          = false;
        bool                    useImm           = false;

        pipeDecode = (pipeDecode_t*)malloc(sizeof(pipeDecode_t));
        if(pipeDecode == NULL){
                fprintf(stderr, "Failed to allocate memory for pipeDecode");
                return NULL;
        }
        memset(pipeDecode, 0, sizeof(pipeDecode_t));

        // Get opcode
        opcode = (instr >> (32-6)) & 0x3F;

        // Decode instruction
        if (opcode == OPCODE_NOP) {
                // Do nothing
                return pipeDecode;
        } else if (opcode == 0x00) {
                // R-Type
                // | opcode (6) | rs1 (5) | rs2 (5) | rd (5) | func (11) |

                rs1  = (instr >> (32-11)) & 0x1F;
                rs2  = (instr >> (32-16)) & 0x1F;
                rd   = (instr >> (32-21)) & 0x1F;
                func = instr & 0x7FF;

                // Acces RF to read the registers
                rs1_val = cpu->regs[rs1];
                rs2_val = cpu->regs[rs2];

                writeRF = true;

                // Get controls signal to use to the next steps

                // To make it simple, the ALU_opcode is the same as func
                ALU_opcode = func;

        } else if ((opcode & 0x2) == 0x1 || (opcode & 0x12) == 0x12) {
                // J-Type
                // | opcode (6) | immediate (26) |
                imm = instr & 0x03FFFFFF;

                // Sign extension
                if(imm >> 25)
                        imm |= 0xFC000000;

                useImm = true;

                // Get controls signal to use to the next steps
                switch (opcode) {
                        ALU_opcode = FUNC_ADD;
                        case OPCODE_J:
                                jmp_eqz_neqz = jump;
                                break;
                        case OPCODE_JAL:
                                jmp_eqz_neqz = jump_link;
                                rd = 31;                                        // Store the NPC to the register 31
                                writeRF = true;
                                break;
                        case OPCODE_BEQZ:
                                jmp_eqz_neqz = eqz;
                                break;
                        case OPCODE_BNEZ:
                                jmp_eqz_neqz = neqz;
                                break;
                        default:
                                // Should never goes here
                                jmp_eqz_neqz = nop;
                                break;
                }
        } else {
                // I-Type
                // | opcode (6) | rs1 (5) | rd (5) | immediate (16) |

                rs1 = (instr >> (32-11)) & 0x1F;
                rd  = (instr >> (32-16)) & 0x1F;
                imm = instr & 0xFFFF;

                // Sign extension
                if(imm >> 15)
                        imm |= 0xFFFF0000;

                // Acces RF to read the registers
                rs1_val = cpu->regs[rs1];

                useImm  = true;
                writeRF = true;

                // Get controls signal to use to the next steps
                switch (opcode) {
                        case OPCODE_ADDI:
                                ALU_opcode = FUNC_ADD;
                                break;
                        case OPCODE_ADDUI:
                                ALU_opcode = FUNC_ADDU;
                                break;
                        case OPCODE_SUBI:
                                ALU_opcode = FUNC_SUB;
                                break;
                        case OPCODE_SUBUI:
                                ALU_opcode = FUNC_SUBU;
                                break;
                        case OPCODE_ANDI:
                                ALU_opcode = FUNC_AND;
                                break;
                        case OPCODE_ORI:
                                ALU_opcode = FUNC_OR;
                                break;
                        case OPCODE_XORI:
                                ALU_opcode = FUNC_XOR;
                                break;
                        case OPCODE_SLLI:
                                ALU_opcode = FUNC_SLL;
                                break;
                        case OPCODE_SRLI:
                                ALU_opcode = FUNC_SRL;
                                break;
                        case OPCODE_SRAI:
                                ALU_opcode = FUNC_SRA;
                                break;
                        case OPCODE_SEQI:
                                ALU_opcode = FUNC_SEQ;
                                break;
                        case OPCODE_SNEI:
                                ALU_opcode = FUNC_SNE;
                                break;
                        case OPCODE_SLTI:
                                ALU_opcode = FUNC_SLT;
                                break;
                        case OPCODE_SGTI:
                                ALU_opcode = FUNC_SGT;
                                break;
                        case OPCODE_SLEI:
                                ALU_opcode = FUNC_SLE;
                                break;
                        case OPCODE_SGEI:
                                ALU_opcode = FUNC_SGE;
                                break;
                        case OPCODE_SLTUI:
                                ALU_opcode = FUNC_SLTU;
                                break;
                        case OPCODE_SGTUI:
                                ALU_opcode = FUNC_SGTU;
                                break;
                        case OPCODE_SLEUI:
                                ALU_opcode = FUNC_SLEU;
                                break;
                        case OPCODE_SGEUI:
                                ALU_opcode = FUNC_SGEU;
                                break;
                        case OPCODE_LW:
                                readMem = true;
                                break;
                        case OPCODE_SW:
                                // The only I-Type instruction that doesn't
                                // need to save into the registers
                                writeRF  = false;
                                writeMem = true;
                                rs2_val = cpu->regs[rd];                // In case of a store, mem[rs1_val + offset] = rs2_val (R[rd])
                                break;
                        default:
                                // Should never goes here
                                break;
                }
        }



        pipeDecode->nextPC      = nextPC;
        pipeDecode->rd          = rd;
        pipeDecode->rs1_val = rs1_val;
        pipeDecode->rs2_val = rs2_val;
        pipeDecode->imm         = imm;

        pipeDecode->jmp_eqz_neqz        = jmp_eqz_neqz;
        pipeDecode->ALU_opcode_t        = ALU_opcode;
        pipeDecode->writeRF             = writeRF;
        pipeDecode->useImm                      = useImm;
        pipeDecode->writeMem            = writeMem;
        pipeDecode->readMem                     = readMem;
        return pipeDecode;
}


pipeEx_t* instruction_exe(void *handle, pipeDecode_t pipeDecode) {

}

// Execute one step
void cpu_step(void* handle) {
    cpu_t* cpu = (cpu_t*)handle;

}

// Get register value
uint32_t cpu_get_reg(void* handle, int idx) {
    cpu_t* cpu = (cpu_t*)handle;
    return cpu->regs[idx];
}

// Get PC
uint32_t cpu_get_pc(void* handle) {
    cpu_t* cpu = (cpu_t*)handle;
    return cpu->pc;
}

// Destroy instance
void memory_destroy(void* handle) {
    free(handle);
}
