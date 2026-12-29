----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.04.2026 20:50:00
-- Design Name: 
-- Module Name: UC - Behavioral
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
-- ALUOP-3 biti
-- "000" => codR 
-- "001" => cod+ 
-- "010" => cod- 
-- "011" => cod& 
-- "100" => cod| 
-- "101" => cod< 

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity UC is
Port(
    instr: in std_logic_vector(5 downto 0);
    bne: out std_logic;
    jmpr: out std_logic;
    regdst: out std_logic;
    extop: out std_logic;
    alusrc: out std_logic;
    branch: out std_logic;
    jump: out std_logic;
    aluop: out std_logic_vector(2 downto 0);
    memwrite: out std_logic;
    memtoreg: out std_logic;
    regwrite: out std_logic
);
end UC;

architecture Behavioral of UC is

begin
process(Instr)
begin -- Br _? <= '0'; JmpR <= '0';
RegDst <= '0'; ExtOp <= '0'; ALUSrc <= '0';
Branch <= '0'; Jump <= '0'; MemWrite <= '0';
MemtoReg <= '0'; RegWrite <= '0'; ALUOp <= "000";
jmpr <= '0'; bne <= '0';
case Instr is
        when "000000" => --R Type
            RegDst <= '1'; 
            RegWrite <= '1';
            ALUOp <= "000";
        when "001010" => -- SLTI
                extop <= '1';
                alusrc <= '1';
                regwrite <= '1';
                aluop <= "101"; -- cod<

            when "001000" => -- ADDI
                extop <= '1';
                alusrc <= '1';
                regwrite <= '1';
                aluop <= "001"; -- cod+

            when "100011" => -- LW
                extop <= '1';
                alusrc <= '1';
                memtoreg <= '1';
                regwrite <= '1';
                aluop <= "001"; -- cod+

            when "101011" => -- SW
                extop <= '1';
                alusrc <= '1';
                memwrite <= '1';
                aluop <= "001"; -- cod+

            when "000100" => -- BEQ
                extop <= '1';
                branch <= '1';
                aluop <= "010"; -- cod- (pentru a face scaderea si a verifica Zero)

            when "001100" => -- ANDI
                alusrc <= '1';
                regwrite <= '1';
                aluop <= "011"; -- cod&

            when "001101" => -- ORI
                alusrc <= '1';
                regwrite <= '1';
                aluop <= "100"; -- cod|

            when "000010" => -- J
                jump <= '1';

            when "000101" => -- BNE
                extop <= '1';
                bne <= '1';     
                aluop <= "010"; 

            when "111111" => -- JR
                jmpr <= '1';

            when others =>
                null; 
        end case;
end process;

end Behavioral;
