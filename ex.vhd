----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 17.04.2026 12:41:42
-- Design Name: 
-- Module Name: ex - Behavioral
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
use IEEE.numeric_std.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ex is
    Port(RD1: in std_logic_vector(31 downto 0);
         RD2: in std_logic_vector(31 downto 0);
         ALUSrc: in std_logic; 
         Ext_Imm: in std_logic_vector(31 downto 0);
         sa: in std_logic_vector(4 downto 0);
         func: in std_logic_vector(5 downto 0);
         ALUOp: in std_logic_vector(2 downto 0);
         PC4: in std_logic_vector(31 downto 0);
         GTZ: out std_logic; 
         Zero: out std_logic;
         ALURes: out std_logic_vector(31 downto 0);
         BrAddr: out std_logic_vector(31 downto 0)
         );
end ex;

 

architecture Behavioral of ex is
signal B: std_logic_vector(31 downto 0);
signal ALUCtrl: std_logic_vector(2 downto 0);
signal C: std_logic_vector(31 downto 0);
begin
B<=RD2 when ALUSrc='0' else Ext_Imm;
process(ALUOp, func)
    begin
        case ALUOp is
            when "000" => -- tip R
                case func is
                    when "100000" => ALUCtrl <= "000"; -- ADD
                    when "100010" => ALUCtrl <= "001"; -- SUB
                    when "000000" => ALUCtrl <= "011"; -- SLL
                    when "000010" => ALUCtrl <= "100"; -- SRL
                    when "100100" => ALUCtrl <= "101"; -- AND
                    when "100101" => ALUCtrl <= "110"; -- OR
                    when "101010" => ALUCtrl <= "111"; -- SLT
                    when "000100" => ALUCtrl <= "011"; -- SLLV
                    when others => ALUCtrl <= "000";
                end case;
            when "001" => ALUCtrl <= "000"; -- ADDI / LW / SW (fac adunare)
            when "010" => ALUCtrl <= "001"; -- BEQ / BNE (fac scadere pentru zero)
            when "011" => ALUCtrl <= "101"; -- ANDI
            when "100" => ALUCtrl <= "110"; -- ORI
            when "101" => ALUCtrl <= "111"; -- SLTI
            when others => ALUCtrl <= "000";
        end case;
end process;

process(RD1, B, ALUCtrl, sa, func)
begin
    
    case ALUCtrl is
        when "000" =>C<=RD1+B;--ADD, ADI, LW, SW
        when "001"=> C<=RD1-B; --SUB, BEQ, BNE
        when "011" => --SLL, SLLV
            if func = "000100" then       
                C <= to_stdlogicvector(to_bitvector(B) sll conv_integer(RD1(4 downto 0)));
            else                          
                C <= to_stdlogicvector(to_bitvector(B) sll conv_integer(sa));
            end if;
        when "100" => C<=to_stdlogicvector(to_bitvector(B) srl conv_integer(sa));--SRL
        when "101"=> C<=RD1 and B;--AND, ANDI
        when "110"=> C<=RD1 or B; --OR, ORI
        when "111"=> --SLT, SLTI
            if signed(RD1)<signed(B) then
                C<=X"00000001";
            else C<=X"00000000";
            end if;
        when others=> C<=(others=>'0');
     end case;
end process;

ALURes<=C;
Zero<='1' when C=X"00000000" else '0';
GTZ<='1' when signed(RD1)>X"00000000" else '0';
BrAddr<=PC4+(Ext_Imm(29 downto 0)&"00");

        

end Behavioral;
