----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.04.2026 17:28:12
-- Design Name: 
-- Module Name: MEM - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity MEM is
Port(
    MemWrite: in std_logic;  
    ALURESin: in std_logic_vector( 31 downto 0);
    RD2: in std_logic_vector(31 downto 0);
    CLK: in std_logic;
    EN: in std_logic;
    MemData: out std_logic_vector(31 downto 0);
    ALURESout: out std_logic_vector(31 downto 0)
);
end MEM;

architecture Behavioral of MEM is
 
type ram_type is array (0 to 63) of std_logic_vector(31 downto 0); 
signal MEM : ram_type := ( 
    4 => X"00000001", -- A[0] (la adresa MIPS 16)
    5 => X"00000002", -- A[1] (la adresa MIPS 20)
    6 => X"00000003", -- A[2] (la adresa MIPS 24)
    7 => X"00000004", -- A[3] (la adresa MIPS 28)
    8 => X"00000005", -- A[4] (la adresa MIPS 32)
    others => X"00000000"); 
begin
-- scriere sincronã cu activare EN
process(clk)
begin
    if rising_edge(clk) then
        if en='1' and MemWrite='1' then
          MEM(conv_integer(ALURESin(7 downto 2))) <= RD2;
        end if;
     end if;
end process;

-- citire asincronã
MemData <= MEM(conv_integer(ALURESin(7 downto 2)));
ALURESout<=ALURESin;

end Behavioral;
