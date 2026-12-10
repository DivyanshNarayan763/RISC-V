# Single-Cycle RISC-V Core

This document describes the tested single-cycle RV32I core developed for the RISC-V AI SoC project. The `pipeline` branch contains the subsequent pipelining work.

## Architecture

The core connects a program counter, instruction memory, decoder, immediate generator, register file, ALU, and data memory. Instruction and data addresses are byte addresses. The data memory contains 256 words of 32 bits each, providing 1 KiB of storage.

The core supports integer arithmetic and logic instructions, conditional branches, JAL, JALR, LUI, and AUIPC. Its load and store support includes:

- Loads: LB, LBU, LH, LHU, LW
- Stores: SB, SH, SW

Byte and halfword loads use sign or zero extension as specified by the instruction. Partial stores update only the selected bytes of a memory word.

## Verification

The load/store program and testbench passed in Vivado simulation. The tests covered signed and unsigned loads, word loads, and byte and halfword stores followed by reads that checked the resulting memory word.

## Vivado elaborated design

The current Vivado elaborated design reports **1,218 cells** and **3,295 nets**. These are elaboration statistics for the current RTL, not synthesized FPGA resource usage.

## Current limitations

- Misaligned halfword and word accesses do not raise exceptions. In the current data-memory module, misaligned loads return zero and misaligned stores do not write.
- Data-memory indexing uses `address[9:2]`, so addresses outside the 1 KiB range alias to entries within it.
- FENCE, ECALL, EBREAK, and trap handling are not implemented.
