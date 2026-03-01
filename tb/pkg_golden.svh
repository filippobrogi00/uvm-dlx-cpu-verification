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

  // WARN: Must be kept in sync manually!
  localparam int unsigned MODEL_DRAM_DEPTH = 48;
  localparam int unsigned MODEL_IRAM_DEPTH = 1024;

  /* Get DRAM data at addr */
  import "DPI-C" function int unsigned cpu_get_dram_location_data(
    chandle handle,
    int     addr
  );


endpackage

`endif  // PKG_GOLDENMODEL_SVH
