// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_SEQUENCE_SVH
`define CLASS_DLX_SEQUENCE_SVH

// Import bins constants
import pkg_const::*;

// Import Base Sequence Item class
`include "SequenceItems/Class_DLX_BaseSeqItem.svh"
// Import Policy Class
`include "SequenceItems/Class_DLX_Policy.svh"
// Import Constraint Classes
`include "SequenceItems/Class_DLX_ITYPE_Constraint.svh"
`include "SequenceItems/Class_DLX_RTYPE_Constraint.svh"
`include "SequenceItems/Class_DLX_JTYPE_Constraint.svh"

/**
 * SEQUENCE : A Sequence is used to build a psuedo-random test program,
 * starting from pseudo-random instructions which are Sequence items.
 */
class Class_DLX_Sequence extends uvm_sequence #(Class_DLX_BaseSeqItem);
  /* Factory */
  // coverage off bcs
  `uvm_object_utils(Class_DLX_Sequence)
  // coverage on bcs

  /*** CLASS MEMBERS ***/
  // Number of program instructions (sequence items). Can be overridden by command line.
  int unsigned numInstructions = 10;

  // Used to randomly pick an instruction type at each iteration.
  rand int unsigned instr_choice;

  // Class to store the currently-randomized instruction
  // via Polymorphism.
  Class_DLX_BaseSeqItem current_instruction;

  /* List of constraints passed to the class when creating the Sequence.
   * It allows to create a Sequence with the specified constraints by specifying
   * them when the Sequence gets created. */
  Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) itype_constraints_list[$];
  Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) rtype_constraints_list[$];
  Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) jtype_constraints_list[$];

  /*** CLASS METHODS ***/

  // Constructor
  function new(string name = "Class_DLX_Sequence",
               Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) _itype_constraints_list[$] = {},
               Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) _rtype_constraints_list[$] = {},
               Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) _jtype_constraints_list[$] = {});
    super.new(name);
    // coverage off b
    // Get numInstructions from config DB (default or overwritten by user)
    if (!uvm_config_db#(int)::get(null, "", "numSeqItems", numInstructions)) begin
      `uvm_error("SEQITEM", "Failed to get numInstructions from DB")
    end
    // coverage on b

    // Set Constraint lists as those specified by the user
    this.itype_constraints_list = _itype_constraints_list;
    this.rtype_constraints_list = _rtype_constraints_list;
    this.jtype_constraints_list = _jtype_constraints_list;
  endfunction

  /**
   * BODY :
   */
  virtual task body();
    // coverage off b
    `uvm_info("GREEN", $sformatf(
              "[ValidProgram Sequence] Generating %0d Instructions", numInstructions), UVM_MEDIUM);
    // coverage on b

    for (int instr_counter = 0; instr_counter < numInstructions; instr_counter++) begin

      /* Randomize every instruction until the last one */
      if (instr_counter < numInstructions - 1) begin

        // Pick from an instruction type randomly
        // NOTE: Can't randomize class variables using .randomize() method, only class objects!
        if (!(std::randomize(
                instr_choice
            ) with {
              instr_choice inside {I_TYPE, J_TYPE, R_TYPE};
            })) begin
          `uvm_error("Class_DLX_Sequence", "Failed to randomize choice!")
        end

        // Create current instruction
        current_instruction = Class_DLX_BaseSeqItem::type_id::create("curr_instr");

        // Generate the instruction randomly based on the chosen (random) type
        case (instr_choice)

          I_TYPE: begin
            // Add user-specified I-TYPE constraints if instruction is I-TYPE
            foreach (itype_constraints_list[i]) begin
              current_instruction.add(itype_constraints_list[i]);
            end
          end

          R_TYPE: begin
            // Add user-specified R-TYPE constraints if instruction is R-TYPE
            foreach (rtype_constraints_list[i]) begin
              current_instruction.add(rtype_constraints_list[i]);
            end
          end

          J_TYPE: begin
            // Add user-specified J-TYPE constraints if instruction is J-TYPE
            foreach (jtype_constraints_list[i]) begin
              current_instruction.add(jtype_constraints_list[i]);
            end
          end
          default:
          `uvm_error("Class_DLX_Sequence", "Randomization resulted in invalid instruction type!")
        endcase

      end else begin
        /* On the last iteration, generate as many STORE operations
           as the number of registers to save their contents into memory. */

        for (int i = 0; i < DLX_CPU_NUMREGS; i++) begin
          // sw imm(rs1), rd = [ lw opcode | rs1 | rd | imm ]
          // mem[imm+rs1] <- rd
          current_instruction = Class_DLX_BaseSeqItem::type_id::create("store_op");
          current_instruction.random_instruction[31:26] = ITYPE_OPCODE_SW;
          current_instruction.random_instruction[25:21] = i;  // rs1 (store at address i)
          current_instruction.random_instruction[20:16] = i;  // rd  (store register Ri content)
          current_instruction.random_instruction[15:0] = 0;  // imm
        end

      end

      // Reserve Sequencer slot for current item
      start_item(current_instruction);

      // Randomize current instruction
      if (!current_instruction.randomize()) begin
        `uvm_error("Class_DLX_Sequence", "Failed to randomize instruction!")
      end

      // Signal the Sequencer that the initialization is done,
      // now Driver can pick up item using .get_next_item()
      finish_item(current_instruction);
    end

    // coverage off b
    `uvm_info("SEQUENCE", $sformatf("body(): Done generating %0d Instructions...", numInstructions),
              UVM_MEDIUM);
    // coverage on b

    // Store into UVM DB variable the final program size
    uvm_config_db#(int unsigned)::set(null, "*", "PROGRAM_SIZE", numInstructions + DLX_CPU_NUMREGS);

  endtask : body

endclass

`endif  // CLASS_DLX_SEQUENCE_SVH
