# Lipsi: an 8-bit processor in Verilog on the Basys 3

> **School of Electrical and Computer Sciences**  
> Indian Institute of Technology, Bhubaneswar  
> **Submitted by:** Vidushi Singh (25EC01053) , P.Venkata Lakshmi Deepthi (25EC01029)  
> **Supervisor:** Dr. Srinivas Boppu  
> **Branch:** ECE


A Verilog implementation of **Lipsi**, the tiny 8-bit accumulator processor by Martin Schoeberl
("Lipsi: Probably the Smallest Processor in the World", ARCS 2018). It is simulated in Vivado and
runs on a Digilent **Basys 3** (Artix-7) board, with switches as input and LEDs plus a
seven-segment display as output.

## Features
- 8-bit accumulator, 8-bit program counter, 16 registers (r0-r15) kept in memory
- One shared 512-byte memory (program 0-255, registers/data 256-511) with one read port and
  one write port; data arrives one clock after the address (block-RAM style)
- Carry flag with `adc` / `sbb`
- Every instruction takes 1 to 3 clock cycles (six-state control machine)
- Self-checking testbench (prints PASS / FAIL)
- Board demo: switches in, LEDs in binary, seven-segment display in decimal
- Two demo programs (Fibonacci and add), selected with one parameter

## Repository structure
```
LIPSI/
├── README.md
├── Processor core/            cpu_core.v, lipsi_mem.v
├── Top module/                lipsi_top.v (processor only), basys3_top.v (board top)
├── Clock Divider/             clkDivider.v
├── Seven Segment Display/     seven_seg_driver.v, seg_7.v
├── Constraint File/           Basys3_LIPSI.xdc
├── Simulation/                tb_lipsi.v
├── Programs/                  Program_1_Fibonacci, Program_2_Adder (copies, for reading)
└── Waveforms/                 Program 1 waveform.png, Program 2 waveform.png
```
`lipsi_top` is the processor alone and is used in simulation. `basys3_top` wraps it with the
clock divider, a reset synchronizer and the display driver, and is used on the board.

## Architecture
- **Memory:** addresses 0-255 hold the program, 256-511 hold the registers and data. Unused
  program bytes are `FF` (exit), so a runaway program stops. Reset does not clear the
  registers, so programs set the registers they use.
- **Control:** six states (FETCH, EXECUTE, STIND, LDIND1, LDIND2, EXIT). While one instruction
  is being fetched, the CPU already asks the memory for what it needs next (a register, an
  operand, or the next instruction).
- **Carry flag:** set by `add`, `sub`, `adc`, `sbb` (register and immediate forms). Logic
  operations, `ld` and shifts do not change it. For `sub` and `sbb` the flag means borrow.
- **I/O:** `io` sends A to the output port `op` and reads the input port `ip` into A.
  `FF` halts the processor.

### Instruction set
| Encoding | Instruction | Operation | Cycles |
|---|---|---|---|
| `0fff rrrr` | add, sub, adc, sbb, and, or, xor, ld rx | A = A f m[r] | 2 |
| `1000 rrrr` | st rx | m[r] = A | 1 |
| `1001 rrrr` | brl rx | m[r] = PC+1, PC = A | 1 |
| `1010 rrrr` | ldind (rx) | A = m[m[r]] | 3 |
| `1011 rrrr` | stind (rx) | m[m[r]] = A | 2 |
| `1100 -fff nn` | addi, subi, adci, sbbi, andi, ori, xori, ldi | A = A f n | 2 |
| `1101 --00 aa` | br | PC = a | 2 |
| `1101 --10 aa` | brz | if A = 0, PC = a | 2 |
| `1101 --11 aa` | brnz | if A != 0, PC = a | 2 |
| `1110 --00` | shl | A = A << 1 | 1 |
| `1110 --01` | shr | A = A >> 1 (logical) | 1 |
| `1111 aaaa` | io | op = A, A = ip | 1 |
| `1111 1111` | exit | halt | - |

## Differences from the paper
| Topic | Paper / original code | This project |
|---|---|---|
| Language and tools | Chisel (Scala), Quartus, Cyclone IV (DE2-115) | Verilog, Vivado, Artix-7 (Basys 3) |
| `adc` / `sbb` | Defined in Table 2; marked TODO in the public code | Implemented with a carry/borrow flag. The exact flag behaviour is our choice |
| Shifts | `1110 --ff` is listed, but the `ff` bits are not defined and the public code does not implement them | `00` = shift left, `01` = shift right (logical). This encoding is our own choice |
| `brl` (branch and link) | Listed in Table 1; not implemented in the public code | Implemented: stores PC+1 in the register, jumps to A |
| `io` | Original decodes only `F0` and updates A one cycle later | Any `1111 aaaa` except `FF` acts as `io`; A is updated at once. 8-bit input `ip` and output `op` |
| `exit` | Stops the tester | Moves to an EXIT state and halts. The testbench waits for it |
| Cycle counts | ALU 2, `st` 1, `stind` 2, `ldind` 3 | Same |
| Testing | Chisel tester, software simulator, co-simulation, assembler | Verilog self-checking testbench. Programs were assembled by hand, with no assembler or software simulator |
| Board features | One input port and one output port | Clock divider, switches, LEDs and a decimal seven-segment display |
| Resource numbers | 162 LEs, 1 block RAM, 136 MHz (core under 100 LEs) | See Results. Not directly comparable (different FPGA) |

## Simulation (Vivado)
1. Add the `.v` files from `Processor core`, `Top module` (only `lipsi_top.v`) as design sources and
   `Simulation/tb_lipsi.v` as a simulation source.
2. In `tb_lipsi.v`, set `PROGRAM` (1 = Fibonacci, 2 = add).
3. Set `tb_lipsi` as the simulation top, run Behavioral Simulation, then type `run all` in the Tcl console.

After changing `PROGRAM`, close the simulation and run Behavioral Simulation again, because the
program is loaded when the design is built.

**Expected console output**
- Program 1: `io:` lines 0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233, then
  `PASS: acc = 0 at exit (about 305 cycles)`.
- Program 2: four `PASS: switches=0x..` lines (0x43 gives 7, 0xFF gives 30, 0x9A gives 19, 0x00 gives 0),
  then `PASS: add program gave the right sum for every test`.

## Waveforms
Signals: `clk` is a 10 ns clock, `rst` is high for the first 25 ns, `ip` is the switch input,
`op` is the output the program sends with `io`, `cycles` counts clock cycles while the
testbench waits for `exit` (Program 1 only), `errors` counts failed checks, and `PROGRAM`
shows which program is running. Both screenshots show only the first 1000 ns.

**Program 1: Fibonacci** (`Waveforms/Program 1 waveform.png`)

<img width="1587" height="795" alt="Program 1 waveform" src="https://github.com/user-attachments/assets/bc608c49-656f-40c7-b9de-c488e247282a" />


- `ip` stays `00`, because this program ignores the switches.
- `op` is `00` after reset, then becomes `01` at about 350 ns, `02` at about 770 ns and `03` at about 980 ns.
- One pass of the loop is 21 clock cycles (about 210 ns), and each pass sends out one number.
  `op` stays at `01` for two passes (about 420 ns) because the series is 0, 1, **1**, 2, and the
  repeated value does not change the output.
- After 1000 ns the run continues with 5, 8, 13, 21, 34, 55, 89, 144 and stops on 233 (`e9`) after
  about 3.1 µs, then the testbench prints PASS.

**Program 2: Add** (`Waveforms/Program 2 waveform.png`)

<img width="1587" height="787" alt="Program 2 waveform" src="https://github.com/user-attachments/assets/0da8d79e-74b2-47b3-bb47-88c99fd554fe" />


- The testbench sets `ip` to `43` (low part 3, high part 4), then to `ff` (15 and 15) at about 620 ns.
- `op` shows `07` at about 175 ns (3 + 4), then `1e` at about 860 ns (30 = 15 + 15).
- The answer appears about 240 ns (around 24 clock cycles) after the switches change. The program
  reads the switches once per loop (17 cycles) and shows the sum at the end of the following loop.
- `errors` stays 0, so every check passed. After 1000 ns the testbench also checks `9a` (19) and `00` (0).

## Running on the Basys 3
1. Add all `.v` files (including `basys3_top.v` and `clkDivider.v`) and `Constraint File/Basys3_LIPSI.xdc`.
2. In `Top module/basys3_top.v`, set `.PROGRAM(1)` (Fibonacci) or `.PROGRAM(2)` (add).
3. Set `basys3_top` as the top module, then run Synthesis, Implementation and Generate Bitstream,
   and program the board.

| Part | Function |
|---|---|
| `W19` | reset (hold for about half a second) |
| SW0-SW3 / SW4-SW7 | first / second number (add program) |
| LEDs LD0-LD7 | `op` in binary |
| Seven-segment display | `op` in decimal (0-255), leading zeros blanked |

The processor clock is divided from 100 MHz to about 25 Hz so the changes are visible. Fibonacci
shows each number for about 0.8 s and stops on 233. The add program updates about every 0.7 s.
To change the speed, edit the compare value in `Clock Divider/clkDivider.v`.

## Demo programs
- **Program 1, Fibonacci** (`Programs/Program_1_Fibonacci`): 14 numbers, from 0 to 233.
- **Program 2, Add** (`Programs/Program_2_Adder`): adds SW0-3 and SW4-7. It splits the switch
  byte with `andi` and four `shr`.

The programs live in `Processor core/lipsi_mem.v`. The files in `Programs/` are copies for
reading. If they ever differ, `lipsi_mem.v` is the correct one.

## Limitations
- The demo programs use only some of the instructions, not every encoding.
- The shift encoding and the carry/borrow details are our own choices.
- The program is fixed when the design is built (no program loader).

## Reference
1. M. Schoeberl, "Lipsi: Probably the Smallest Processor in the World," in *Architecture of Computing Systems – ARCS 2018*, LNCS vol. 10793, pp. 18–30, Springer, 2018. DOI: 10.1007/978-3-319-77610-1_2
2. Original Lipsi Chisel implementation (BSD 2-Clause): https://github.com/schoeberl/lipsi
3. Xilinx, *7 Series FPGAs Memory Resources User Guide*, UG473.
