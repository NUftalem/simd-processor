# Dual-ALU SIMD Processor on FPGA (VHDL · Nexys A7)

A small **SIMD (Single Instruction, Multiple Data)** processor written in VHDL and running on a **Digilent Nexys A7-100T** (Artix-7) FPGA. A control unit sends **one instruction to two 4-bit arithmetic units at the same time**. Each unit works on its own data from its own memory, so every step produces **two results in parallel**. The user steps through 8 memory addresses with a button, and the seven-segment display shows the instruction, the address and both results live.

> **Example:** instruction `000` (A + B) at address 0 → ALU 1 computes 1 + 1 = **2** while ALU 2 computes 8 + 1 = **9**, in the same cycle

*ENGG 3050 Lab 3, University of Guelph*

---

## Features
- **SIMD architecture:** one control unit drives **two identical ALUs** in parallel
- **8 arithmetic instructions** (add, subtract both ways, increment, decrement, 1's/2's complement), reusing the 4-bit arithmetic unit from Lab 2
- **Signed-overflow detection:** for subtraction instructions the carry LED shows two's-complement overflow instead of the raw carry
- **Four on-chip data memories** (A and B for each ALU), 8 × 4-bit each, stepped through by an address counter that wraps 7 → 0
- **Control unit** with Step, Pause/Continue and Reset
- **Synchronized and debounced buttons** (two-flip-flop synchronizer, edge detection, 20 ms lockout)
- **Four-digit multiplexed seven-segment display:** Instruction | Address | Result 1 | Result 2
- **Self-checking testbench** for the arithmetic unit (9 test cases)

---

## Architecture

```mermaid
flowchart LR
    SW["Switches<br/>SW2..SW0 = instruction"] --> CU
    BTN["BTNC Step<br/>BTNL Pause<br/>BTND Reset<br/>(debounced)"] --> CU["Control Unit"]

    CU -- "ADVANCE" --> ADDR["Address Counter<br/>0 → 7 → 0"]
    CU -- "ALU_SEL (same to both)" --> ALU1
    CU -- "ALU_SEL (same to both)" --> ALU2

    ADDR --> M1["Memory A1 / B1"]
    ADDR --> M2["Memory A2 / B2"]

    M1 --> ALU1["ALU 1<br/>(4-bit AU)"]
    M2 --> ALU2["ALU 2<br/>(4-bit AU)"]

    ALU1 -- "Result 1" --> DISP["7-Segment<br/>Instr | Addr | R1 | R2"]
    ALU2 -- "Result 2" --> DISP
    ADDR --> DISP
    ALU1 -- "Carry / Overflow" --> LED0["LED 0"]
    ALU2 -- "Carry / Overflow" --> LED1["LED 1"]
```

**Why this is SIMD:** both ALUs get the *same* instruction (`ALU_SEL`) but read *different* data (memories 1 and 2) at the same address. That's the idea behind the vector units in modern CPUs and GPUs: one instruction, many data elements processed at once.

### Instruction Set
| Instruction (S1 S0 Cin) | Operation |
|:-----------------------:|-----------|
| `000` | A + B |
| `001` | A − B *(LED shows signed overflow)* |
| `010` | NOT A + B |
| `011` | B − A *(LED shows signed overflow)* |
| `100` | A − 1 |
| `101` | A + 1 |
| `110` | NOT A (1's complement) |
| `111` | −A (2's complement) |

### Data Memory
| Address | ALU 1: A | ALU 1: B | ALU 2: A | ALU 2: B | A + B (ALU 1 / ALU 2) |
|:-------:|:--------:|:--------:|:--------:|:--------:|:---------------------:|
| 0 | 1 | 1 | 8 | 1 | 2 / 9 |
| 1 | 2 | 1 | 7 | 2 | 3 / 9 |
| 2 | 3 | 2 | 6 | 3 | 5 / 9 |
| 3 | 4 | 2 | 5 | 4 | 6 / 9 |
| 4 | 5 | 3 | 4 | 5 | 8 / 9 |
| 5 | 6 | 3 | 3 | 6 | 9 / 9 |
| 6 | 7 | 4 | 2 | 7 | B / 9 |
| 7 | 8 | 4 | 1 | 8 | C / 9 |

### Files
| File | Description |
|------|-------------|
| `src/au.vhd` | 1-bit AU cell (mux + full adder), 4-bit `AU` with signed-overflow detection |
| `src/control_unit.vhd` | Control unit: sends the instruction to both ALUs and controls stepping and pausing |
| `src/simd_top.vhd` | `simd_core` (memories, address counter, two ALUs) and `simd_top` (buttons, display, LEDs) |
| `tb/au_tb.vhd` | Self-checking testbench for the arithmetic unit |
| `constraints/nexys_a7.xdc` | Pin and clock constraints for the Nexys A7-100T |

---

## Board Controls (Nexys A7-100T)

| Control | Function |
|---------|----------|
| `SW2` / `SW1` / `SW0` | Instruction bits **S1 / S0 / Cin** |
| `BTNC` | **Step**: move to the next address |
| `BTNL` | **Pause / Continue**: while paused, Step is ignored |
| `BTND` | **Reset**: address back to 0 |
| `LED0` / `LED1` | Carry (or signed overflow) from ALU 1 / ALU 2 |
| 7-segment, left → right | **Instruction \| Address \| Result 1 \| Result 2** (hex) |

---

## Results

**Device:** Xilinx Artix-7 `xc7a100tcsg324-1` (Nexys A7-100T)  
**Tool:** Vivado 2016.3  
**Clock:** 100 MHz (10 ns period)

### Resource Utilization (post-implementation)
| Resource | Used | Available | Utilization |
|----------|-----:|----------:|------------:|
| Slice LUTs | 107 | 63,400 | 0.17% |
| Slice Registers (FF) | 73 | 126,800 | 0.06% |
| Slices | 36 | 15,850 | 0.23% |
| Block RAM | 0 | 135 | 0% |
| DSP | 0 | 240 | 0% |
| Bonded IOB | 25 | 210 | 11.90% |

The small memories are built from LUTs, so no Block RAM is needed.

### Timing (post-route)
| Metric | Value |
|--------|------:|
| Worst Negative Slack (WNS) | **+5.451 ns** |
| Worst Hold Slack (WHS) | +0.238 ns |
| Failing endpoints | 0 |
| Estimated Fmax | **~220 MHz** |

All timing constraints are met at 100 MHz, and the bitstream was generated successfully.

---

## Simulation

The testbench `tb/au_tb.vhd` checks the arithmetic unit used by both ALUs, with `assert` statements for 9 cases: addition (including a negative operand), A − B, B − A, 2's complement, increment and decrement.

![Simulation waveform](docs/waveform.png)

---

## Repository Structure
```
simd-processor/
├── src/          # VHDL design files
├── tb/           # Self-checking testbench
├── constraints/  # Nexys A7-100T .xdc
├── scripts/      # create_project.tcl (rebuilds the Vivado project)
└── docs/         # Screenshots and reports
```

---

## How to Build

1. Clone the repo:
   ```bash
   git clone https://github.com/NUftalem/simd-processor.git
   cd simd-processor
   ```
2. Recreate the Vivado project:
   ```bash
   vivado -mode batch -source scripts/create_project.tcl
   ```
3. Open `vivado_project/simd_processor.xpr` in Vivado.
4. **Simulate:** Run Simulation → Run Behavioral Simulation
5. **Build for the board:** Run Synthesis → Run Implementation → Generate Bitstream, then program the Nexys A7 with Hardware Manager.

---

## What I Learned
- How SIMD parallelism works: one instruction stream driving several datapaths
- Separating a design into a **control path** (control unit, address counter) and a **datapath** (memories, ALUs)
- Reusing a verified module (the Lab 2 arithmetic unit) as a building block
- Detecting signed overflow in two's-complement subtraction
- Making push buttons reliable with synchronizers, edge detection and debouncing

---

## Future Improvements
- [ ] Add a system-level testbench that steps through all 8 addresses and checks both ALU outputs
- [ ] Latch the instruction on each Step (the control unit already has an instruction register for this)
- [ ] Scale to 4 or more ALU lanes using `for ... generate`
- [ ] Add an auto-run mode that steps through memory on a timer
- [ ] Store results back into a result memory

---

## Author
**Nuftalem Daniel**  
[LinkedIn](https://www.linkedin.com/in/nuftalem-daniel-81a36a308) · [GitHub](https://github.com/NUftalem)
