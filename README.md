\# RISC-V AI SoC — Single-Cycle Core



This branch contains the tested single-cycle RV32I core. Each instruction completes its datapath work in one clock cycle.



\## Implemented



\- Program counter, instruction memory, decoder, immediate generator, register file, and ALU

\- Arithmetic and logic instructions, branches, JAL, JALR, LUI, and AUIPC

\- Byte-addressed data memory with 256 × 32-bit entries (1 KiB)

\- Loads: LB, LBU, LH, LHU, LW

\- Stores: SB, SH, SW



\## Verification



The load/store test program and testbench passed in Vivado simulation. They check sign extension, zero extension, and partial byte and halfword writes.



\## Current limitations



\- Misaligned halfword and word accesses do not raise exceptions.

\- Data-memory addresses above 1 KiB wrap because indexing uses address\[9:2].

\- ECALL, EBREAK, FENCE, and traps are not implemented.

