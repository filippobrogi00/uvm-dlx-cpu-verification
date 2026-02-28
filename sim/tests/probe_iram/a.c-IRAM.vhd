library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use ieee.std_logic_textio.all;

-- Instruction memory for DLX
-- Memory filled by a process which reads from a file
entity IRAM is
  generic (
    RAM_DEPTH : integer := 48;
    I_SIZE    : integer := 32);
  port (
    nRst : in std_logic;
    Addr : in std_logic_vector(I_SIZE - 1 downto 0);
    Dout : out std_logic_vector(I_SIZE - 1 downto 0)
  );

end IRAM;

architecture IRam_Bhe of IRAM is
  -- IRAM Signal
  type RAMtype is array (0 to RAM_DEPTH - 1) of std_logic_vector(I_SIZE - 1 downto 0);
  signal IRAM_mem        : RAMtype;

  -- 1 when the process has finished loading firmware into the IRAM
  signal FIRMWARE_LOADED : std_logic := '0';

  -- 1 when IRAM is ready to work
  signal IRAM_READY      : std_logic := '0';

begin -- IRam_Bhe

  IRAM_READY <= '1' when (nRst = '1' and FIRMWARE_LOADED = '1' and (not Is_X(Addr)))
    else
    '0';

  Dout <= IRAM_mem(to_integer(unsigned(Addr))) when IRAM_READY = '1'
    else
    (others => 'X');

  -- NOTE: Improved basic process, also refills missing NOPs that compiler strips away.
  -- purpose: This process is in charge of filling the Instruction RAM with the firmware
  -- type   : combinational
  -- inputs : Rst
  -- outputs: IRAM_mem
  -- FILL_MEM_P : process (nRst)

  --   -- Assembly file related constants
  --   file asm_fp                        : text;
  --   constant FILENAME_ASM_BASIC        : string  := "./null.asm"; -- modified by script
  --   constant FILENAME_ASM_BASIC_LENGTH : integer := 8;            -- modified by script
  --   variable asm_line                  : line;
  --   variable asm_string                : string(1 to 3);
  --   type type_nop_array is array(natural range 0 to FILENAME_ASM_BASIC_LENGTH - 1) of std_logic;
  --   variable NopsArray                 : type_nop_array;

  --   -- Memory file related constants
  --   file mem_fp                        : text;
  --   constant FILENAME_MEM_BASIC        : string  := "./null.bin.mem"; -- modified by script
  --   constant FILENAME_MEM_BASIC_LENGTH : integer := 8;                -- modified by script
  --   variable file_line                 : line;
  --   variable tmp_data_u                : std_logic_vector(I_SIZE - 1 downto 0);

  --   variable mem_file_index            : integer := 0;
  --   variable iram_index                : integer := 0;
  --   variable nop_array_index           : integer := 0;

  -- begin -- process FILL_MEM_P
  --   if (nRst = '0') then

  --     -- Initialize NopsArray to all '0' (VHDL defaults to 'U')
  --     for k in 0 to FILENAME_ASM_BASIC_LENGTH - 1 loop
  --       NopsArray(k) := '0';
  --     end loop;

  --     file_open(asm_fp, FILENAME_ASM_BASIC, READ_MODE);
  --     LOOP_AsmFile : for i in 0 to FILENAME_ASM_BASIC_LENGTH - 1 loop

  --       readline(asm_fp, asm_line);

  --       -- Skip comments and empty lines in the ASM program
  --       if asm_line.all'length = 0 or asm_line.all(1) = '#' then
  --         next LOOP_AsmFile; -- continue;
  --       end if;

  --       asm_string := asm_line.all(1 to 3);

  --       -- if NOP encountered, set element to 1
  --       if asm_string = "nop" or asm_string = "NOP" then
  --         NopsArray(i) := '1';
  --       end if;

  --     end loop LOOP_AsmFile;
  --     file_close(asm_fp);

  --     -- Reset indices before mem file loop
  --     iram_index      := 0;
  --     nop_array_index := 0;

  --     file_open(mem_fp, FILENAME_MEM_BASIC, READ_MODE);
  --     LOOP_BasicFillMem : while not endfile(mem_fp) loop

  --       -- Read the line
  --       readline(mem_fp, file_line);

  --       -- Handle non-empty lines
  --       if file_line.all'length /= 0 then
  --         hread(file_line, tmp_data_u);

  --         -- Skip forward in NopsArray past any NOP slots to find
  --         -- the slot that corresponds to this mem file line
  --         -- If this line is a NOP instruction, land on a NOP slot
  --         if tmp_data_u = X"54000000" then
  --           -- Advance to the next NOP slot
  --           while nop_array_index < FILENAME_ASM_BASIC_LENGTH and
  --             NopsArray(nop_array_index) = '0' loop
  --             nop_array_index := nop_array_index + 1;
  --           end loop;
  --           -- Insert this NOP and all consecutive NOPs
  --           while nop_array_index < FILENAME_ASM_BASIC_LENGTH and
  --             NopsArray(nop_array_index) = '1' loop
  --             IRAM_mem(iram_index) <= X"54000000";
  --             iram_index      := iram_index + 1;
  --             nop_array_index := nop_array_index + 1;
  --           end loop;
  --         else
  --           -- Non-NOP instruction: just insert it
  --           IRAM_mem(iram_index) <= tmp_data_u;
  --           iram_index      := iram_index + 1;
  --           nop_array_index := nop_array_index + 1;
  --         end if;

  --         -- Empty line: skip (NOPs already handled above when we see 54000000)
  --       end if;

  --     end loop LOOP_BasicFillMem;
  --     file_close(mem_fp);

  --     -- Handle trailing NOPs at end of program
  --     while nop_array_index < FILENAME_ASM_BASIC_LENGTH and
  --       NopsArray(nop_array_index) = '1' loop
  --       IRAM_mem(iram_index) <= X"54000000";
  --       iram_index      := iram_index + 1;
  --       nop_array_index := nop_array_index + 1;
  --     end loop;

  --     FIRMWARE_LOADED <= '1';
  --   end if;

  -- end process FILL_MEM_P;
  FILL_MEM_P : process (nRst)

    file mem_fp                 : text;
    constant FILENAME_MEM_BASIC : string := "./null.bin.mem";
    variable file_line          : line;
    variable tmp_data_u         : std_logic_vector(I_SIZE - 1 downto 0);
    variable iram_index         : integer := 0;

  begin
    if (nRst = '0') then

      iram_index := 0;

      file_open(mem_fp, FILENAME_MEM_BASIC, READ_MODE);
      while not endfile(mem_fp) loop
        readline(mem_fp, file_line);
        if file_line.all'length /= 0 then
          hread(file_line, tmp_data_u);
          IRAM_mem(iram_index) <= tmp_data_u;
          iram_index := iram_index + 1;
        end if;
      end loop;
      file_close(mem_fp);

      FIRMWARE_LOADED <= '1';
    end if;

  end process FILL_MEM_P;

end IRam_Bhe;