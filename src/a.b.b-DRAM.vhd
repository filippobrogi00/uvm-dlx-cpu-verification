library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Data memory for DLX
entity DRAM is
	generic (
		RAM_DEPTH : integer := 48;
		D_SIZE    : integer := 32);
	port (
		nRst    : in std_logic;
		DRAM_WE : in std_logic; -- DRAM Write Enable
		DRAM_RE : in std_logic; -- DRAM Read Enable
		DataIN  : in std_logic_vector(D_SIZE - 1 downto 0);
		Addr    : in std_logic_vector(D_SIZE - 1 downto 0);
		Dout    : out std_logic_vector(D_SIZE - 1 downto 0));
end DRAM;

architecture DRam_Bhe of DRAM is

	type RAMtype is array (0 to RAM_DEPTH - 1) of std_logic_vector(D_SIZE - 1 downto 0); -- of integer;

	signal DRAM_mem : RAMtype;

begin -- DRam_Bhe

	process (DRAM_WE, Addr, nRst, DataIN)
	begin

		if nRst = '0' then -- Reset DRAM
			for DRAMCell in 0 to (RAM_DEPTH - 1) loop
				DRAM_mem(DRAMCell) <= (others => '0');
			end loop;
			Dout <= (others => '0');

		else -- nRst = '1' Normal operation
			Dout <= (others => '0');

			if (DRAM_WE = '0' and DRAM_RE = '1') then -- Read from DRAM.
				if (to_integer(unsigned(Addr)) >= 0 and to_integer(unsigned(Addr)) < RAM_DEPTH) then
					Dout <= DRAM_mem(to_integer(unsigned(Addr)));
				else
					Dout <= (others => '0');
				end if;

			elsif (DRAM_WE = '1' and DRAM_RE = '0') then -- Write to DRAM.
				if (to_integer(unsigned(Addr)) >= 0 and to_integer(unsigned(Addr)) < RAM_DEPTH) then
					DRAM_mem(to_integer(unsigned(Addr))) <= DataIN;
				end if;
				Dout <= (others => '0');

			else -- Invalid operation
				Dout <= (others => '0');
			end if;

		end if; -- nRst

	end process;

end DRam_Bhe;