// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_SEQUENCE_SVH
`define CLASS_DLX_SEQUENCE_SVH

// Import bins constants
import pkg_const::*;


// Import sequence items classes
`include "./SequenceItems/Class_DLX_ITYPE_SeqItem.svh"
`include "./SequenceItems/Class_DLX_RTYPE_SeqItem.svh"
`include "./SequenceItems/Class_DLX_JTYPE_SeqItem.svh"

/**
 * SEQUENCE : A Sequence is used to build a psuedo-random test program,
 * starting from pseudo-random instructions which are Sequence items.
 */
class Class_DLX_ValidProgram_Sequence extends uvm_sequence #(Class_DLX_BaseSeqItem);
  // Register to factory (does not extend uvm_component -> use uvm_component_utils)
  // coverage off bcs
  `uvm_component_utils(Class_DLX_ValidProgram_Sequence)
  // coverage on bcs

  /* CLASS MEMBERS */
  int unsigned numInstructions = 10;

  // Instruction types to be generated
  Class_DLX_LegalITYPE_SeqItem legal_itype_instr;
  Class_DLX_LegalRTYPE_SeqItem legal_rtype_instr;
  Class_DLX_LegalJTYPE_SeqItem legal_jtype_instr;

  // Classs Handle to store the currently-randomized instruction
  // via Polymorphism.
  Class_DLX_BaseSeqItem current_instruction;

  // Used to randomly pick an instruction type at each iteration.
  rand int unsigned instr_choice;
  constraint choice {instr_choice inside {I_TYPE, J_TYPE, R_TYPE};}

  // Last instruction's (expect STORE) Destination Register (RF address)
  // int unsigned program_result_reg;
  // constraint program_result_reg inside { [0:DLX_CPU_NUMREGS-1] };

  // Constructor
  function new(string name = "Class_DLX_ValidProgram_Sequence");
    super.new(name);
    // coverage off b
    // Get numInstructions from config DB (default or overwritten by user)
    if (!uvm_config_db#(int)::get(null, "", "numSeqItems", numInstructions)) begin
      `uvm_error("SEQITEM", "Failed to get numInstructions from DB")
    end
    // coverage on b
  endfunction

  /**
   * BODY :
   */
  virtual task body();
    // coverage off b
    `uvm_info("GREEN", $sformatf(
              "[ValidProgram Sequence] Generating %0d Instructions", numInstructions),
              UVM_MEDIUM);
    // coverage on b

    for (genvar instr_counter=0; instr_counter < numInstructions; instr_counter++) begin

      /* Randomize every instruction until the last one */
      if (instr_counter < numInstructions-1) begin

        // Pick from an instruction type randomly
        if (!instr_choice.randomize()) begin
          `uvm_error("Class_DLX_Sequence", "Failed to randomize choice!")
        end

        // Generate the instruction randomly based on the chosen (random) type
        case (instr_choice)
          I_TYPE: current_instruction = Class_DLX_LegalITYPE_SeqItem::type_id::create("legal_itype_instr");
          R_TYPE: current_instruction = Class_DLX_LegalRTYPE_SeqItem::type_id::create("legal_rtype_instr");
          J_TYPE: current_instruction = Class_DLX_LegalJTYPE_SeqItem::type_id::create("legal_jtype_instr");
          default:
          `uvm_error("Class_DLX_Sequence", "Randomization resulted in invalid instruction type!")
        endcase

        // On the second-to-last iteration, save the Destination Register for
        // subsequent STORE operation
        // if (instr_counter == numInstructions-2) begin
        //   case (instr_choice)
        //     I_TYPE: program_result_reg = current_instruction[20:16];
        //     I_TYPE: program_result_reg = current_instruction[15:11];
        //     J_TYPE:
        //     default:
        //       `uvm_error("Class_DLX_Sequence", "Randomization resulted in invalid instruction type!")
        //   endcase
        // end


      end else begin
        /* On the last iteration, generate as many STORE operations
           as the number of registers to save their contents into memory. */

        for (genvar i = 0; i < DLX_CPU_NUMREGS; i++) begin
          // sw imm(rs1), rd = [ lw opcode | rs1 | rd | imm ]
          // mem[imm+rs1] <- rd
          current_instruction = Class_DLX_BaseSeqItem::type_id::create("store_op");
          current_instruction[31:26] = ITYPE_OPCODE_SW;
          current_instruction[25:21] = i; // rs1
          current_instruction[20:16] = program_result_reg; // rd
          current_instruction[15:0] = 0; // imm
        end

      end


      // Reserve Sequencer slot for current item
      start_item(dlx_sequenceItem);

      // Randomize current instruction
      if (!current_instruction.randomize()) begin
        `uvm_error("Class_DLX_Sequence", "Failed to randomize instruction!")
      end

      // Signal the Sequencer that the initialization is done,
      // now Driver can pick up item using .get_next_item()
      finish_item(dlx_sequenceItem);
    end

    // coverage off b
    `uvm_info("SEQUENCE", $sformatf("body(): Done generating %0d Instructions...", numInstructions
              ), UVM_MEDIUM);
    // coverage on b

    // Store into UVM DB variable the final program size
    uvm_config_db#(int unsigned)::set(null, "", "PROGRAM_SIZE", numInstructions+DLX_CPU_NUMREGS);

  endtask : body

endclass

`endif  // CLASS_DLX_SEQUENCE_SVH
