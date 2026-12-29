----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01.03.2026 20:36:37
-- Design Name: 
-- Module Name: test_env - Behavioral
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

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is
component MPG
    Port(enable: out STD_LOGIC;
    btn: in STD_LOGIC;
    clk:in STD_LOGIC);
end component;

component IFetch
Port(Jump: in std_logic;
    JumpAddress: in std_logic_vector(31 downto 0);
    PCSrc: in std_logic;
    BranchAddress: in std_logic_vector(31 downto 0);
    EN: in std_logic;
    RST: in std_logic;
    CLK: in std_logic; 
    instruction: out std_logic_vector(31 downto 0);
    pc: out std_logic_vector(31 downto 0);
    JmpR: in std_logic;
    JRAddress: in std_logic_vector(31 downto 0));
end component;

component ID 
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
end component;

component UC 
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
end component;

component SSD
    Port(
    clk: in STD_LOGIC;
    digits: in STD_LOGIC_VECTOR(31 downto 0);
    an: out STD_LOGIC_VECTOR(7 downto 0);
    cat: out STD_LOGIC_VECTOR(6 downto 0));
end component;

component ex
    Port(
         RD1: in std_logic_vector(31 downto 0);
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
end component;

component MEM
    Port(
    MemWrite: in std_logic;  
    ALURESin: in std_logic_vector( 31 downto 0);
    RD2: in std_logic_vector(31 downto 0);
    CLK: in std_logic;
    EN: in std_logic;
    MemData: out std_logic_vector(31 downto 0);
    ALURESout: out std_logic_vector(31 downto 0));
end component;

signal digits, instr, pc4: std_logic_vector(31 downto 0):=(others=>'0');
signal en:STD_LOGIC:='0';

signal regdst, extop, alusrc, branch, bne, jump, jmpr, memwrite, memtoreg, regwrite: std_logic:='0';
signal aluop: std_logic_vector(2 downto 0):="000";

signal rd1, rd2, ext_imm: std_logic_vector(31 downto 0);
signal func: std_logic_vector(5 downto 0);
signal sa: std_logic_vector(4 downto 0);

signal gtz, zero: std_logic;
signal alures, braddr, memdata, alures_out, wd: std_logic_vector(31 downto 0);
signal pcsrc: std_logic;
signal jump_address: std_logic_vector(31 downto 0);

begin
wd<=alures_out when memtoreg='0' else memdata;
pcsrc <= (branch and zero) or (bne and (not zero));
jump_address <= pc4(31 downto 28) & (instr(25 downto 0) & "00");

monopulse: MPG port map(en, btn(0), clk);
display: SSD port map(clk=> clk, digits => digits, an=> an, cat=> cat);
fetch: IFetch port map(jump, jump_address, pcsrc, braddr, en, btn(1), clk, instr, pc4, jmpr, rd1);
id_instr: ID port map(regwrite, instr(25 downto 0), regdst, en, extop,wd, rd1, rd2, func, sa, ext_imm, clk);
control_unit: UC port map(instr(31 downto 26), bne, jmpr, regdst, extop, alusrc, branch, jump, aluop, memwrite, memtoreg, regwrite);
execute: ex port map(rd1, rd2, alusrc,ext_imm, sa, func,aluop,pc4,gtz,zero,alures,braddr);
memory: MEM port map(memwrite, alures, rd2, clk, en, memdata, alures_out);

process(sw(7 downto 5), instr, pc4, rd1, rd2, ext_imm, alures, memdata, wd)
    begin
        case sw(7 downto 5) is
            when "000" => digits <= instr;
            when "001" => digits <= pc4;
            when "010" => digits <= rd1;
            when "011" => digits <= rd2;
            when "100" => digits <= ext_imm;
            when "101" => digits <= alures;
            when "110" => digits <= memdata; 
            when "111" => digits <= wd;  
            when others => digits <= (others => '0');
        end case;
    end process;
    
led(12 downto 0) <= aluop & regdst & extop & alusrc & branch & jump & memwrite & memtoreg & regwrite & bne & jmpr;
led(15 downto 13) <= (others => '0');


end Behavioral;
