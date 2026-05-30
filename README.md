# 8-bit Single-Cycle Processor in Verilog HDL

> A complete 8-bit single-cycle CPU with a MIPS-inspired instruction set, built from the ground up in Verilog HDL — from individual ALU gates all the way to a working processor backed by an instruction/data cache memory hierarchy.

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue)
![Icarus Verilog](https://img.shields.io/badge/Simulator-Icarus%20Verilog-green)
![GTKWave](https://img.shields.io/badge/Waveforms-GTKWave-orange)
![Assembler](https://img.shields.io/badge/Toolchain-C%20%2F%20Python-lightgrey)

---

## Overview

This project implements an **8-bit single-cycle processor** that executes one instruction per
clock cycle. It was developed incrementally across the **CO224 – Computer Architecture** lab
series (Group 18), starting from assembly programming and primitive logic, and ending in a fully
functional CPU connected to a two-level memory hierarchy.

The processor supports **18 instructions** spanning arithmetic, logic, shift/rotate, data
transfer, and control-flow operations, and is paired with a custom **assembler** that converts
human-readable assembly into the machine-code memory image (`instr_mem.mem`) loaded by the
testbench.

The headline artifact is the final design in
[`Lab 06/Lab 06 Part 03/Lab06 Part03/`](Lab%2006/Lab%2006%20Part%2003/Lab06%20Part03/), which
adds instruction and data caches with FSM-driven miss handling on top of the single-cycle core.

**Key features**
- Single-cycle datapath with program counter, register file, ALU, and control unit
- 8 general-purpose 8-bit registers
- Custom 18-instruction MIPS-inspired ISA (arithmetic, logic, shift/rotate, load/store, branch/jump)
- Hardware multiplier and barrel-style shift/rotate units built in the ALU
- Two's-complement subtraction and signed multiply support
- Instruction & data caches with `BUSYWAIT`-based pipeline stalling on misses
- C and Python assemblers to generate the memory image
- Self-checking testbenches with GTKWave waveform output

---

## Architecture

The complete single-cycle datapath:

![Complete datapath](Lab%2005/Lab%2005%20Part%2005/part%205%20full%20With%20mux/Complete%20Diagram.jpg)

**Execution flow (per cycle):**

1. **Fetch** — The `pc` module holds the address of the current instruction. The instruction
   cache (`icache`) serves the 32-bit instruction, fetching a block from instruction memory
   (`imem`) on a miss and asserting `BUSYWAIT` to stall the pipeline.
2. **Decode** — The `control_unit` decodes the 8-bit opcode into control signals
   (`WRITEENABLE`, `ALUOP`, `COMP_SELECT`, `IMMEDIATE_SELECT`, `JUMP`, `BRANCH`, `REVERSE`,
   `READ`, `WRITE`, `MEM_SELECT`).
3. **Register read** — The `reg_file` reads two source operands. A two's-complement unit and
   selection muxes prepare ALU operands (e.g. subtraction reuses the adder via negation).
4. **Execute** — The `alu` performs the selected operation (forward, add, AND, OR, multiply,
   shift-left, arithmetic-shift-right, rotate-right) and produces a `ZERO` flag for branches.
5. **Memory** — For load/store instructions, the ALU result is the address. The data cache
   (`dcache`) services the access, fetching/writing back blocks to data memory (`dmem`) on a
   miss and stalling via `BUSYWAIT`.
6. **Write-back** — A mux selects between the ALU result and memory read data, writing the
   result back to the destination register.
7. **Next PC** — `PC + 4` by default; branch (`beq`/`bne`) and jump (`j`) targets are computed
   by adding a sign-extended offset, selected by the branch/zero logic.

The cache controllers are driven by finite state machines that sequence miss handling
(idle → compare tag → read/write-back → update):

![Cache FSM](Lab%2006/Lab%2006%20Part%2002/Lab%2006%20Part%2002/FSM/Untitled%20Diagram.drawio.png)

An earlier (cache-free) version of the datapath is also preserved for reference:

![Early datapath](Lab%2005/Lab%2005%20Part%2003/CPU-Part3.jpg)

---

## Instruction Format

Each instruction is a **32-bit** word:

| Bits      | Field                | Notes                                             |
|-----------|----------------------|---------------------------------------------------|
| `[31:24]` | Opcode               | 8-bit operation selector                          |
| `[23:16]` | Destination / offset | Dest register in `[18:16]`; branch/jump offset    |
| `[15:8]`  | Source 1             | First source register in `[10:8]`                 |
| `[7:0]`   | Source 2 / immediate | Second source register in `[2:0]`, or immediate   |

Register fields are 3 bits wide (8 registers). The immediate occupies the full low byte.

---

## Instruction Set

| Mnemonic | Opcode (hex) | Operation                                              |
|----------|:------------:|--------------------------------------------------------|
| `loadi`  | `0x00`       | Load destination register with an immediate value      |
| `mov`    | `0x01`       | Copy one register into another                         |
| `add`    | `0x02`       | Add two registers                                      |
| `sub`    | `0x03`       | Subtract (via two's-complement add)                    |
| `and`    | `0x04`       | Bitwise AND                                            |
| `or`     | `0x05`       | Bitwise OR                                             |
| `j`      | `0x06`       | Unconditional jump (PC-relative offset)                |
| `beq`    | `0x07`       | Branch if two registers are equal                      |
| `mult`   | `0x08`       | Signed multiply two registers                          |
| `bne`    | `0x09`       | Branch if two registers are not equal                  |
| `ror`    | `0x0A`       | Rotate right by immediate                              |
| `sra`    | `0x0B`       | Arithmetic shift right by immediate                    |
| `sll`    | `0x0C`       | Logical shift left by immediate                        |
| `srl`    | `0x0D`       | Logical shift right by immediate                       |
| `lwd`    | `0x0E`       | Load word, address held in a register                  |
| `lwi`    | `0x0F`       | Load word, address given as immediate                  |
| `swd`    | `0x10`       | Store word, address held in a register                 |
| `swi`    | `0x11`       | Store word, address given as immediate                 |

**Example program** (`lab6_marking.s`):

```asm
loadi 0 0x09      ; r0 = 9
loadi 1 0x01      ; r1 = 1
swd   0 1         ; store r0 at address in r1
swi   1 0x00      ; store r1 at address 0
lwd   2 1         ; r2 = mem[r1]
sub   4 0 1       ; r4 = r0 - r1
swi   4 0x02      ; store r4 at address 2
lwi   5 0x02      ; r5 = mem[2]
```

---

## Core Modules (final design)

| File              | Responsibility                                                       |
|-------------------|---------------------------------------------------------------------|
| `cpu.v`           | Top-level datapath wiring all components together                   |
| `control_unit.v`  | Opcode → control-signal decoder                                     |
| `alu.v`           | ALU: forward, add, AND, OR, multiply, shift, rotate, `ZERO` flag    |
| `modules.v`       | Shared primitives (muxes, two's-complement, adders, reverse units)  |
| `reg_file.v`      | 8 × 8-bit register file with synchronous write, async read          |
| `pc.v`            | Program counter with reset and `HOLD` (stall) support               |
| `icache.v` / `imem.v` | Instruction cache + instruction memory                          |
| `dcache.v` / `dmem.v` | Data cache + data memory                                        |
| `cpu_tb.v`        | Testbench: clock/reset generation, memory wiring, VCD dump          |
| `CO224Assembler.c` / `assembler.py` | Assembly → machine-code (`instr_mem.mem`)         |

---

## Build & Run

> **Toolchain:** [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`/`vvp`),
> [GTKWave](https://gtkwave.sourceforge.net/) for waveforms, plus `gcc`/`python3` for the
> assembler. On macOS: `brew install icarus-verilog gtkwave`.

From the final design directory
([`Lab 06/Lab 06 Part 03/Lab06 Part03/`](Lab%2006/Lab%2006%20Part%2003/Lab06%20Part03/)):

**1. Assemble a program into a memory image**

```bash
# Using the provided C assembler
gcc CO224Assembler.c -o CO224Assembler
./generate_memory_image.sh lab6_marking.s   # → produces instr_mem.mem

# ...or the Python assembler
python3 assembler.py lab6_marking.s
```

**2. Compile and simulate the CPU**

```bash
iverilog -o cpu_tb cpu_tb.v
vvp cpu_tb
```

**3. Inspect the waveforms**

```bash
gtkwave cpu_wavedata.vcd
```

The testbench loads `instr_mem.mem`, pulses `RESET`, and prints register state while dumping a
VCD for waveform analysis.

---

## Repository Structure & Lab Progression

The repo preserves the full incremental build-up across the lab series:

| Lab        | What it adds                                                                       |
|------------|------------------------------------------------------------------------------------|
| **Lab 01–04** | Assembly programming exercises (MIPS/ARM-style, simulated in VisUAL) — `.s` programs covering arithmetic, loops, and control flow |
| **Lab 05** | Builds the processor: ALU + register file → custom assembler → single-cycle CPU datapath (Parts 1–5) |
| **Lab 06** | Adds memory: data memory → two-level memory hierarchy with instruction/data caches and FSM-based miss handling (Parts 1–3) |

The most complete, polished implementation lives in
[`Lab 06/Lab 06 Part 03/Lab06 Part03/`](Lab%2006/Lab%2006%20Part%2003/Lab06%20Part03/).

---

## Credits

Developed by **Group 18** as part of the **CO224 – Computer Architecture** course.

Tools: Verilog HDL · Icarus Verilog · GTKWave · C · Python · VisUAL.
