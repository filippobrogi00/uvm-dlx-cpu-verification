// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_RANDOMPROGRAM_SEQUENCE_SVH
`define CLASS_DLX_RANDOMPROGRAM_SEQUENCE_SVH

// Import bins constants
import pkg_const::*;

// Import Base Sequence Item class
`include "../SequenceItems/Class_DLX_BaseSeqItem.svh"
// Import Policy Class
`include "../SequenceItems/Class_DLX_Policy.svh"
// Import Constraint Classes
`include "../SequenceItems/Class_DLX_ITYPE_Constraint.svh"
`include "../SequenceItems/Class_DLX_RTYPE_Constraint.svh"
`include "../SequenceItems/Class_DLX_JTYPE_Constraint.svh"

/**
 * RANDOM PROGRAM SEQUENCE : This Sequence is used to build a random test program,
 * starting from random instructions which are Sequence items.
 */
class Class_DLX_RandomProgram_Sequence extends uvm_sequence #(Class_DLX_BaseSeqItem);
  /* Factory */
  // coverage off bcs
  `uvm_object_utils(Class_DLX_RandomProgram_Sequence)
  // coverage on bcs

  /*** CLASS MEMBERS ***/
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
  function new(string name = "Class_DLX_RandomProgram_Sequence",
               Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) _itype_constraints_list[$] = {},
               Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) _rtype_constraints_list[$] = {},
               Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) _jtype_constraints_list[$] = {});

    super.new(name);
    `uvm_info("GREEN", "[SEQUENCE] DEBUG: new() called", UVM_MEDIUM)

    // Set Constraint lists as those specified by the user
    this.itype_constraints_list = _itype_constraints_list;
    this.rtype_constraints_list = _rtype_constraints_list;
    this.jtype_constraints_list = _jtype_constraints_list;

  endfunction

  /**
   * BODY : Generates a Random Program Sequence, constraining each instruction
   * to be compliant with the constaints specified at Sequence creation time.
   */
  virtual task body();
    // List of allowed instruction types, based on non-empty constraint lists
    // specified at Sequence-creation time.
    instr_type_t allowed_types[$];
    if (itype_constraints_list.size() > 0 && itype_constraints_list[0] != null)
      allowed_types.push_back(I_TYPE);
    if (rtype_constraints_list.size() > 0 && rtype_constraints_list[0] != null)
      allowed_types.push_back(R_TYPE);
    if (jtype_constraints_list.size() > 0 && jtype_constraints_list[0] != null)
      allowed_types.push_back(J_TYPE);

    /*** Random Program Sequence generation ***/
    for (
        int instr_counter = 0; instr_counter < IRAM_DEPTH - (2 * DLX_RF_NUMREGS); instr_counter++
    ) begin

      /* Randomize every instruction until there are only DLX_RF_NUMREGS remaining DRAM locations available */

      // If user specified just one instruction type, pick every instruction from that type.
      if (allowed_types.size() == 1) begin

        instr_choice = allowed_types[0];

      end else begin
        /* If instead multiple types are specified, randomly choose between them
             for each instruction being randomly generated. */

        // First randomize the choice based on specified types
        if (!(std::randomize(instr_choice) with {instr_choice inside {allowed_types};})) begin
          `uvm_fatal("Class_DLX_RandomProgram_Sequence", "Failed to randomize choice!")
        end
      end

      // Then create the instruction based on the currently-chosen type
      current_instruction = Class_DLX_BaseSeqItem::type_id::create("random_instr");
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
        `uvm_fatal("Class_DLX_RandomProgram_Sequence",
                   "Randomization resulted in invalid instruction type!")
      endcase

      // Reserve Sequencer slot for current item
      start_item(current_instruction);

      // Randomize current instruction considering constraints inside the corresponding list
      if (!current_instruction.randomize()) begin
        `uvm_fatal("Class_DLX_RandomProgram_Sequence", "Could not randomize current instruction!")
      end

      // Signal Sequencer that initialization is done,
      // now Driver can pick up item using .get_next_item()
      finish_item(current_instruction);
    end

    // coverage off b
    // `uvm_info("SEQUENCE", "body(): Done generating Random Program...", UVM_MEDIUM);
    // coverage on b

  endtask : body

endclass

`endif  // CLASS_DLX_RANDOMPROGRAM_SEQUENCE_SVH
