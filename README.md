# Single-cycle RISC-V CPU in Verilog

A single-cycle RISC-V processor written in Verilog for the **Computer Organization and Design** course (Lab 4) at the Department of Electrical and Computer Engineering, University of Thessaly.
It was built in two phases and simulated with **Icarus Verilog** and **GTKWave**.

| Phase | Instructions | Where |
|-------|--------------|-------|
| A | R-type: `add`, `sub`, `and`, `or`, `slt` (+ `xor`) | tag [`phaseA-final`](../../tree/phaseA-final) |
| B | Phase A + `addi`, `lw`, `sw`, `beq`, `bne` | branch `main` |

## Datapath (Phase B)

![Phase B datapath](docs/datapath_phaseB.svg)

Orange blocks are new in Phase B (Immediate Generator, Data Memory, ALUSrc / MemToReg / PC multiplexers).
The Phase A datapath is in [`docs/datapath_phaseA.svg`](docs/datapath_phaseA.svg).

**Timing**
- `posedge clock`: the PC is updated (PC + 4, or PC + immediate for a taken branch).
- Everything else (instruction fetch, decode, register read, ALU, muxes) is combinational.
- `negedge clock`: the Register File and the Data Memory are written.
- `reset` is asynchronous and active-low: PC = 0 and all registers = 0 (memories are not cleared).

## Files

| File | Contents |
|------|----------|
| `cpu.v` | Datapath: PC, instruction fields, wires, module instances, muxes, branch logic |
| `control.v` | Control Unit: decodes `opcode`, `funct3`, `funct7` into 8 control signals |
| `library.v` | `ALU`, `RegFile` (32 × 32-bit), `Memory` (1024 words), `ImmediateGenerator` |
| `constants.h` | Opcodes and ALU operation codes |
| `testbench.v` | Testbench (provided by the course): loads `program.hex`, sets `x[i] = i`, prints the registers |
| `program.hex` | Test program (16 instructions) |
| `waveform.gtkw` | GTKWave layout with the main datapath signals |
| `Makefile` | Build, run and open the waveform |

### Control signals

| Instr | RegWrite | ALUSrc | MemRead | MemWrite | MemToReg | BranchEQ | BranchNEQ | ALUControl |
|-------|:-:|:-:|:-:|:-:|:-:|:-:|:-:|------|
| R-type | 1 | 0 | 0 | 0 | 0 | 0 | 0 | from funct3/funct7 |
| addi | 1 | 1 | 0 | 0 | 0 | 0 | 0 | ADD |
| lw | 1 | 1 | 1 | 0 | 1 | 0 | 0 | ADD |
| sw | 0 | 1 | 0 | 1 | 0 | 0 | 0 | ADD |
| beq | 0 | 0 | 0 | 0 | 0 | 1 | 0 | SUB |
| bne | 0 | 0 | 0 | 0 | 0 | 0 | 1 | SUB |

## How to run

Requirements: `iverilog` and `gtkwave` (Linux: `sudo apt install iverilog gtkwave`).

```bash
make        # compile, run the simulation and open GTKWave
make clean  # remove the executable
```

To run Phase A:

```bash
mkdir -p ../phaseA
git archive phaseA-final | tar -x -C ../phaseA
cd ../phaseA && make
```

## Test program and results (Phase B)

The testbench initializes `x[i] = i` before the program starts.

| PC | Instruction | Result |
|----|-------------|--------|
| 0x00 | `addi x5, x0, 12` | x5 = 12 |
| 0x04 | `addi x6, x0, 5` | x6 = 5 |
| 0x08 | `add x7, x5, x6` | x7 = 17 |
| 0x0C | `sw x7, 0(x0)` | mem[0] = 17 |
| 0x10 | `lw x8, 0(x0)` | x8 = 17 |
| 0x14 | `beq x7, x8, +8` | taken → 0x1C |
| 0x18 | `addi x9, x0, 1` | skipped (x9 = 9) |
| 0x1C | `sub x10, x7, x6` | x10 = 12 |
| 0x20 | `bne x10, x5, +8` | not taken |
| 0x24 | `addi x11, x0, 44` | x11 = 44 |
| 0x28 | `bne x8, x6, +8` | taken → 0x30 |
| 0x2C | `addi x12, x0, 2` | skipped (x12 = 12) |
| 0x30 | `slt x13, x6, x5` | x13 = 1 |
| 0x34 | `sw x13, 4(x0)` | mem[1] = 1 |
| 0x38 | `lw x14, 4(x0)` | x14 = 1 |
| 0x3C | `add x15, x14, x11` | x15 = 45 |

All values match the simulation output.

## Waveform

![GTKWave, Phase B](docs/waveform_phaseB.png)

One instruction per 10 ns cycle. The marker at 88 ns is on `beq x7, x8, +8`: the ALU computes 17 − 17 = 0, so `zero = 1` and the branch is taken.

## Author

**Bonis Mixalis**  
Department of Electrical and Computer Engineering, University of Thessaly  
2026
