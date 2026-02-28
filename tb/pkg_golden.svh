/**
 * Package for imoprting the C Golden Model structures
 * and functions via DPI-C.
 */

`ifndef PKG_GOLDENMODEL_SVH
`define PKG_GOLDENMODEL_SVH

package pkg_goldenmodel;

  /***************************
   * GOLDEN MODEL DATA TYPES *
   ***************************/
  // typedef struct  {
  //   int unsigned instr;
  //   int unsigned nextPC;
  //   byte [64] instr_str;
  // } pipeFetch_t;

  // typedef enum {
  //   nop,
  //   jump,
  //   jump_link,
  //   eqz,
  //   neqz
  // } jump_t;

  // typedef struct packed {
  //   int unsigned  rs1_val;
  //   int unsigned  rs2_val;
  //   byte unsigned rd;
  //   int unsigned  imm;

  //   shortint unsigned ALU_opcode;
  //   jump_t            jmp_eqz_neqz;
  //   bit               writeRF;
  //   bit               useImm;
  //   bit               writeMem;
  //   bit               readMem;

  //   // Propagate old signals
  //   int unsigned nextPC;

  //   // Extra
  //   char [64] instr_str;
  // } pipeDecode_t;

  // typedef struct {
  //   // New signals to feed the next steps
  //   int unsigned ALU_out;  // It can be:
  //                          //  the address for MEM
  //                          //  the new PC
  //                          //  output of a computation
  //   bit jump;  // If true PC = computedPC

  //   // Controls
  //   bit writeRF;
  //   bit writeMem;
  //   bit readMem;

  //   // Propagate old signals
  //   int unsigned nextPC;
  //   int unsigned rs2_val;  // To be used as DRAM_data
  //   byte rd;

  //   // Extra
  //   char [64] instr_str;
  // } pipeEx_t;

  // typedef struct {
  //   // New signals to feed the next steps
  //   int unsigned DRAM_out;

  //   // Controls
  //   bit  writeRF;
  //   bit  readMem;
  //   bit  jump;     // If true PC = computedPC

  //   // Propagate old signals
  //   int unsigned ALU_out;
  //   int unsigned nextPC;
  //   byte rd;

  //   // Extra
  //   char [64] instr_str;

  // } pipeMem_t;


  // import "DPI-C" context function pipeFetch_t* instruction_fetch(chandle handle);
  // import "DPI-C" context function pipeDecode_t* instruction_decode(chandle handle, pipeFetch_t* pipeFetch);
  // import "DPI-C" context function pipeEx_t* instruction_exe(chandle handle, pipeDecode_t* pipeDecode);
  // import "DPI-C" context function pipeMem_t* instruction_mem(chandle handle, pipeEx_t *pipeEx);
  // import "DPI-C" context function void instruction_WB(chandle handle, pipeMem_t *pipeMem);


  typedef struct {
    int unsigned pc;
    int unsigned regs[32];
    int unsigned DRAM[1024];
    int unsigned IRAM[1024];
  } cpu_t;

  // import "DPI-C" cpu_t cpu;

  /**************************
   * GOLDEN MODEL FUNCTIONS *
   **************************/

  /* Execute one CPU Step */
  import "DPI-C" function void cpu_step(chandle handle);

  /* Get the contents of a CPU register */
  import "DPI-C" function int unsigned cpu_get_reg(
    chandle handle,
    int     idx
  );

  /* Get the current PC */
  import "DPI-C" function int unsigned cpu_get_pc(chandle handle);

  /* Load the specified instruction into Instruction Memory */
  import "DPI-C" function void cpu_load_instr(
    chandle      handle,
    int          addr,
    int unsigned instr
  );

  /* Get memory contents (check last memory operation, both address and value) */
  import "DPI-C" function int unsigned cpu_get_mem_access_addr(chandle handle);
  import "DPI-C" function int unsigned cpu_get_mem_access_data(chandle handle);

  /* Get data stored inside the model's DRAM at address "addr" */
  import "DPI-C" function int unsigned cpu_get_mem_data(
    chandle handle,
    int     addr
  );

  /* Initialize CPU */
  import "DPI-C" function chandle cpu_create();

  /* Reset CPU at startup */
  import "DPI-C" function void cpu_reset(chandle handle);

  /* Get CPU IRAM data at specified address */
  import "DPI-C" function int unsigned cpu_get_iram_location_data(
    chandle handle,
    int     addr
  );

  // NOTE: WARN: Must be kept in sync manually!
  localparam int unsigned MODEL_DRAM_DEPTH = 48;
  localparam int unsigned MODEL_IRAM_DEPTH = 1024;

  /* Get DRAM data at addr */
  import "DPI-C" function int unsigned cpu_get_dram_location_data(
    chandle handle,
    int     addr
  );


  /********************
   * GLOBAL VARIABLES *
   ********************/
  // Handle used to access C model CPU structures.
  // cpu_t cpu_model;
  chandle global_handle;
  // global_handle = cpu_t'{}

endpackage

`endif  // PKG_GOLDENMODEL_SVH
