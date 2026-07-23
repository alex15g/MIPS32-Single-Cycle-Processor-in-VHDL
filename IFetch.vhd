----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.04.2026 13:07:24
-- Design Name: 
-- Module Name: IFetch - Behavioral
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

entity IFetch is
   Port( Jump: in std_logic;
    JumpAddress: in std_logic_vector(31 downto 0);
    PCSrc: in std_logic;
    BranchAddress: in std_logic_vector(31 downto 0);
    EN: in std_logic;
    RST: in std_logic;
    CLK: in std_logic; 
    instruction: out std_logic_vector(31 downto 0);
    pc: out std_logic_vector(31 downto 0);
    JmpR: in std_logic;
    JRAddress: in std_logic_vector(31 downto 0)
    );
end IFetch;

architecture Behavioral of IFetch is
signal pcCurrent: std_logic_vector(31 downto 0):=(others=>'0');
signal muxBranch: std_logic_vector(31 downto 0):=(others=>'0');
signal pc4: std_logic_vector(31 downto 0):=(others=>'0');
signal d, d1: std_logic_vector(31 downto 0):=(others=>'0');

-- Programul parcurge un vector A de 5 elemente, pre-existent in memoria de date 
-- (incepand de la adresa 10). Pentru fiecare element A[i], calculeaza si 
-- suprascrie in memorie valoarea: A[i] = A[i] * (2^i), iar apoi face suma elementelor vectorului.
-- Inmultirea cu puterea lui 2 este realizata hardware folosind SLLV.
type tROM is array (0 to 31) of std_logic_vector(31 downto 0);
signal ROM : tROM := (
"00000000000000000000100000100000", --X"00000820", 00: add $1, $0, $0   i=0, contor
"00100000000001000000000000000101", --X"20040005", 01: addi $4, $0, 5   dimens vector(nr iter)=5
"00100000000000100000000000010000", --X"20020010", 02: addi $2, $0, 16  adresa start a vectorului A in memorie
"00000000000000000011000000100000", --X"00003020", 03: add $6, $0, $0   suma=0
"00010000001001000000000000001000", --X"10240008", 04: beq $1, $4, 8    daca con=nr iter iesim din bucla

"10001100010000110000000000000000", --X"8C430000", 05: lw $3, 0($2)       citeste A[i] din memorie in $3
"00000000001000110001100000000100", --X"00231804", 06: sllv $3, $3, $1    $3 = A[i] * 2^i
"10101100010000110000000000000000", --X"AC430000", 07: sw $3, 0($2)       suprascrie vechea val cu rezultatul
"10001100010001010000000000000000", --X"8C450000", 08: lw $5, 0($2)       citeste imediat de la aceeasi adresa(cerinta load dupa store)
"00000000110001010011000000100000", --X"00C53020", 09: add $6, $6, $5     actualizez suma=suma+$5
"00100000010000100000000000000100", --X"20420004", 10: addi $2, $2, 4     incrementeaza adresa cu 4, urmatorul element din sir
"00100000001000010000000000000001", --X"20210001", 11: addi $1, $1, 1     i++
"00001000000000000000000000000100", --X"08000004", 12: j 4                salt la indexul 4 (BEQ)

"10101100000001100000000001010000", --X"AC060050", 13: sw $6, 80($0)      salveaza suma finala la adresa 80
others=>X"00000000");

begin
process(CLK, RST)
begin
    if RST='1' then
        pcCurrent<=(others=>'0');
    elsif rising_edge(CLK) then
        if EN ='1' then
            pcCurrent<=d;
        end if;
    end if;
end process;

pc4<=pcCurrent+x"00000004";
muxBranch<=BranchAddress when PCSrc='1' else pc4;
d1<=JumpAddress when Jump='1' else muxBranch;
d<=JRAddress when JmpR='1' else d1;
Instruction<=ROM(conv_integer(pcCurrent(6 downto 2)));
PC<=pc4;



end Behavioral;
