# MIPS32 Single-Cycle Processor in VHDL

## Description
This project represents the implementation of a **Single-Cycle MIPS32 processor** in VHDL. The processor was designed, synthesized, and successfully tested on a **Nexys A7 FPGA** development board using Xilinx Vivado.

Unlike pipelined architectures, this processor executes each instruction entirely within a single clock cycle (CPI = 1). While this simplifies the control logic and eliminates data/control hazards, the clock frequency is determined by the longest critical path (typically the `LW` instruction).

## Features & Architecture
* **Instruction Set:** Supports basic arithmetic and logic instructions, memory access (`LW`, `SW`), and control flow instructions (`BEQ`, `BNE`, `J`, `JR`).
* **Additional Instructions:** `SLLV` (Shift Left Logical Variable), `SLT` (Set on Less Than).
* **Datapath Design:** Features a unified datapath connecting the main modules (Instruction Fetch, Decode, Execute, Memory, and Write Back) directly, without intermediate pipeline registers.
* **Control Unit:** Generates all control signals (`RegDst`, `ExtOp`, `ALUSrc`, `ALUOp`, `MemWrite`, `MemtoReg`, `RegWrite`, `Branch`, `Jump`) concurrently in the same clock cycle, directly driving the multiplexers and functional units.
* **No Hazards:** Because every instruction finishes completely before the next one starts, there are no data or control hazards to manage.

## Test Program
To validate the hardware functionality, a MIPS assembly program was loaded into the ROM (`Instruction Fetch`), which iterates through a 5-element array stored in the Data Memory.

**Algorithm:**
For each element $A[i]$ in the memory, the processor calculates $A[i] = A[i] \cdot 2^i$ (using the `SLLV` logical shift instruction for fast multiplication), overwrites the old memory value, and computes the total sum of the newly generated elements. 

At the end of the execution, the processor enters an infinite loop (`J 23`) to prevent executing uninitialized memory addresses. The final computed sum (129 decimal / **0x81 hexadecimal**) is successfully displayed and remains stable on the board's Seven Segment Display (SSD).

## Technologies Used
* **Hardware Description Language:** VHDL
* **Development Environment:** Xilinx Vivado
* **Hardware:** Digilent Nexys A7 (Artix-7 FPGA)

## Project Structure
* `src/`: VHDL sources, with `test_env.vhd` as the top module
* `docs/`: documentation and schematics
* `bitstream/`: ready-to-load `.bit` file
