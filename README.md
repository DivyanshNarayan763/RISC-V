# RISC-V Processor Core

A SystemVerilog RISC-V processor project developed from a tested single-cycle core into a five-stage pipelined core. The pipelined version is the current development path; the `single-cycle` branch preserves the earlier implementation.

## Current design

The core has five stages: instruction fetch (IF), decode (ID), execute (EX), memory access (MEM), and writeback (WB). Pipeline registers carry instruction data and control signals between stages.

The pipeline includes:

- Forwarding from EX/MEM and MEM/WB to EX operands, including store data and branch comparisons
- A stall and bubble for an immediate load-use dependency
- Conditional branch prediction in IF using a 16-entry table of two-bit saturating counters
- Branch prediction updates and misprediction correction in EX, with PC redirection and flushing of younger instructions
- `JAL` and `JALR` resolution in EX
- Register writeback for ALU operations, loads, `LUI`, `AUIPC`, `JAL`, and `JALR`

Loads support `LB`, `LBU`, `LH`, `LHU`, and `LW`. Stores support `SB`, `SH`, and `SW`.

## Memory-mapped GPIO

The core includes a 32-bit memory-mapped GPIO peripheral. Each bit corresponds to one GPIO pin:

| Address | Register | Purpose |
|---|---|---|
| `0x4000_0000` | `DIR` | Set each pin as an input or output |
| `0x4000_0004` | `OUT` | Set the value driven on output pins |
| `0x4000_0008` | `IN` | Read the observed pin levels |

The MEM-stage address decoder selects data RAM or GPIO. GPIO supports word, byte, and aligned halfword accesses, including signed and unsigned loads. `IN` is read-only.

## Verification status

The single-cycle core passed a Vivado simulation test covering byte, halfword, and word loads and stores, including sign extension, zero extension, and partial writes.

The pipelined core passed directed self-checking simulations covering forwarding, load-use stalls, branches and jumps, `JAL` and `JALR` link values, `LUI`, `AUIPC`, memory access, and a WB-to-ID register bypass.

A branch predictor test exercised counter training, a correct taken prediction, both directions of misprediction correction, and wrong-path flushing. GPIO tests exercised CPU writes and reads of `DIR`, `OUT`, and `IN`, physical pin behavior in simulation, partial stores, and signed and unsigned byte and halfword loads.

An exploratory Vivado implementation on an `xc7a35tcpg236-3` met a 10 ns clock constraint. This result applies to the synthesized design as currently connected; it is not a measured maximum frequency for the eventual SoC.

## Repository layout

- `src/` — SystemVerilog design files and program memory
- `tb/` — simulation testbenches
- `docs/` — design documentation and images

## Next steps

1. Expand directed verification for forwarding priority, load-use dependencies, branch conditions, jumps, memory access sizes, and GPIO edge cases.
2. Develop a program-memory and external interface suitable for running programs on an FPGA.
3. Extend the memory map and connect additional peripherals, including the systolic-array accelerator.
4. Add exception and trap handling where appropriate.
5. Study assertions, coverage, and UVM as the verification environment grows.

## Current limitations

- `ECALL`, `EBREAK`, `FENCE`, and traps are not implemented.
- Misaligned halfword and word accesses do not raise exceptions.
- Data RAM has 256 × 32-bit entries (1 KiB). The top-level address decoder selects it only for addresses below `0x0000_0400`.
- Unmapped data reads currently return zero; unmapped stores have no selected destination.
- The current instruction memory is a fixed program ROM loaded for simulation.
- Verification consists of directed tests and is not comprehensive ISA or hazard coverage.