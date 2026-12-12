# RISC-V Processor Core

A SystemVerilog RISC-V processor project developed from a tested single-cycle core into a five-stage pipelined core. The pipelined version is the current development path; the `single-cycle` branch preserves the earlier implementation.

## Current design

The core has five stages: instruction fetch (IF), decode (ID), execute (EX), memory access (MEM), and writeback (WB). Pipeline registers carry instruction data and control signals between stages.

The current pipeline includes:

- Forwarding from EX/MEM and MEM/WB to EX operands, including store data and branch comparisons
- A stall and bubble for an immediate load-use dependency
- Branch and jump resolution in EX, with PC redirection and flushing of younger instructions
- Register writeback for ALU operations, loads, `LUI`, `AUIPC`, `JAL`, and `JALR`

The implemented load variants are `LB`, `LBU`, `LH`, `LHU`, and `LW`. Stores support `SB`, `SH`, and `SW`.

## Verification status

The single-cycle core passed a Vivado simulation test covering byte, halfword, and word loads and stores, including sign extension, zero extension, and partial writes.

The pipelined core passed an integrated self-checking simulation covering forwarding, a load-use stall, taken and untaken branches, branch and jump flushes, `JAL` and `JALR` link values, `LUI`, `AUIPC`, and memory writes. This is an initial pipeline test, not complete instruction or hazard coverage.

## Repository layout

- `src/` — SystemVerilog design files and program memory
- `tb/` — simulation testbenches
- `docs/` — design documentation and images

## Next steps

1. Expand the self-checking testbenches into focused tests for forwarding priority, load-use dependencies, every branch condition, jumps, and all load/store variants.
2. Add assertions and coverage to identify missing cases and catch pipeline control errors earlier.
3. Study UVM and evaluate where a UVM-based verification environment would help as the core and SoC grow.
4. Add exception and trap handling, including the currently unsupported system instructions where appropriate.
5. Continue toward interconnect, peripherals, and AI hardware integration.

## Current limitations

- `ECALL`, `EBREAK`, `FENCE`, and traps are not implemented.
- Misaligned halfword and word accesses do not raise exceptions.
- Data memory uses 256 × 32-bit entries (1 KiB); addresses beyond that range wrap because indexing uses `address[9:2]`.
- The pipelined core has passed an integrated directed test but has not yet undergone comprehensive verification.
