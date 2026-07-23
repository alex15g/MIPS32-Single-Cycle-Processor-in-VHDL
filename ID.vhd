----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.04.2026 20:02:37
-- Design Name: 
-- Module Name: ID - Behavioral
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

entity ID is
     Port(
     regwr : in std_logic; 
     instr: in std_logic_vector(25 downto 0);
     regdst: in std_logic;
     en: in std_logic;
     extop: in std_logic; 
     wd: in std_logic_vector(31 downto 0);
     rd1: out std_logic_vector(31 downto 0);
     rd2: out std_logic_vector(31 downto 0);
     func: out std_logic_vector(5 downto 0);
     sa: out std_logic_vector(4 downto 0);
     ext_imm: out std_logic_vector(31 downto 0);
     clk: in std_logic
     );
end ID;

architecture Behavioral of ID is
component rf 
port ( clk : in std_logic; 
 ra1 : in std_logic_vector(4 downto 0);  -- Read Address 1 
 ra2 : in std_logic_vector(4 downto 0);  -- Read Address 2 
 wa : in std_logic_vector(4 downto 0);  -- Write Address 
 wd : in std_logic_vector(31 downto 0); -- Write Data 
 regwr : in std_logic;     -- comanda RegWrite
 en: in std_logic; 
 rd1 : out std_logic_vector(31 downto 0); -- Read Data 1 
 rd2 : out std_logic_vector(31 downto 0)); -- Read Data 2 
end component;
signal wadr: std_logic_vector(4 downto 0);
begin
mem: rf port map(clk, instr(25 downto 21), instr(20 downto 16), wadr , wd, regwr, en, rd1,rd2);
wadr<=instr(20 downto 16) when regdst='0' else instr(15 downto 11);

ext_imm <= (X"FFFF" & instr(15 downto 0)) when (extop = '1' and instr(15) = '1') else 
           (X"0000" & instr(15 downto 0));

func<=instr(5 downto 0);
sa<=instr(10 downto 6);
end Behavioral;
