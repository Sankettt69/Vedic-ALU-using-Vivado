<h1 align="center">Vedic ALU Using Xilinx Vivado</h1>

<p align="center">
<b>Digital Design | Verilog HDL | Vedic Mathematics | FPGA | Xilinx Vivado</b>
</p>

---

## 📌 Project Overview

This project implements an **8-bit Arithmetic Logic Unit (ALU) based on Vedic mathematics** in Verilog HDL, and takes it through the full Xilinx Vivado flow: simulation, elaboration, synthesis, implementation, and timing, utilization and power analysis.

The ALU takes two 8-bit operands and a 4-bit opcode, and supports **arithmetic** (add, subtract, multiply, divide), **logic** (AND, OR, XOR, XNOR, NOT, NAND, NOR) and **shift/transfer** (shift left, shift right, pass-through) operations. It produces a 16-bit result along with four status flags: **Zero, Carry, Overflow and Valid**.

Multiplication uses the **Urdhva-Tiryagbhyam** sutra and division uses **Paravartya-Yojayet**, both as dedicated Vedic modules.

---

## 🎯 Objectives

- Design an 8-bit ALU in Verilog using Vedic arithmetic blocks.
- Build the multiplier hierarchically from 2×2 to 4×4 to 8×8 units.
- Verify the design with a testbench.
- Run synthesis and implementation in Vivado with timing constraints.
- Analyze FPGA resource utilization, timing, and power.

---

## 🛠️ Tools & Technologies

| Component | Technology |
|-----------|------------|
| Hardware Description Language | Verilog HDL |
| Design & Simulation Tool | Xilinx Vivado (`TODO: version`) |
| Arithmetic Style | Vedic mathematics (Urdhva-Tiryagbhyam, Paravartya-Yojayet) |
| Target Device | Xilinx Artix-7 (32,600 LUTs, 65,200 FFs) `TODO: exact part number` |
| Constraints | `constraints_vedic.xdc` |
| Verification | Testbench, Vivado Simulator (XSim) |

---

## ⚙️ Design Implementation

### Interface

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `a` | Input | 8 | First operand |
| `b` | Input | 8 | Second operand |
| `opcode` | Input | 4 | Operation select |
| `result` | Output | 16 | Operation result |
| `zero_flag` | Output | 1 | Set when `result` is zero |
| `carry_flag` | Output | 1 | Carry out (add, sub) or bit shifted out (shifts) |
| `overflow_flag` | Output | 1 | Signed overflow (add, sub) |
| `valid_flag` | Output | 1 | Cleared to `0` on divide-by-zero |

### Supported Operations

| Opcode | Operation | Description | Flags affected |
|--------|-----------|-------------|----------------|
| `0000` | ADD | `a + b` (8-bit result, carry out in `carry_flag`) | Z, C, V |
| `0001` | SUB | `a + (~b + 1)`, two's complement (Nikhilam-style) method | Z, C, V |
| `0010` | MUL | Vedic 8×8 multiplication (Urdhva-Tiryagbhyam), full 16-bit product | Z |
| `0011` | DIV | Vedic division (Paravartya-Yojayet), `result = {quotient, remainder}` | Z, Valid |
| `0100` | AND | `a & b` | Z |
| `0101` | OR | `a \| b` | Z |
| `0110` | XOR | `a ^ b` | Z |
| `0111` | XNOR | `~(a ^ b)` | Z |
| `1000` | NOT | `~a` (operand A only) | Z |
| `1001` | NAND | `~(a & b)` | Z |
| `1010` | NOR | `~(a \| b)` | Z |
| `1011`, `1100` | Unused | Result is `0` | Z |
| `1101` | SHL | `a << 1`, bit 7 goes to `carry_flag` | Z, C |
| `1110` | SHR | `a >> 1`, bit 0 goes to `carry_flag` | Z, C |
| `1111` | PASS | Passes `a` through unchanged | Z |

**Divide-by-zero:** when `b = 0` on a DIV, the ALU sets `result = 16'hFFFF` and drives `valid_flag` low.

### Module Hierarchy

```text
alu_vedic_wrapper1        (top module used for implementation)
└── alu_vedic             (opcode decoder, flags, ADD/SUB/logic/shift)
    ├── vedic_8x8         (Urdhva-Tiryagbhyam multiplier)
    │   └── vedic_4x4
    │       └── vedic_2x2
    └── vedic_div_8       (Paravartya-Yojayet divider)
```

| Module | Description |
|--------|-------------|
| `alu_vedic.v` | Core ALU. Selects the operation from `opcode` and generates the Zero, Carry, Overflow and Valid flags. |
| `vedic_2x2.v` | Basic 2×2 Vedic multiplier block. |
| `vedic_4x4.v` | 4×4 multiplier built from 2×2 blocks. |
| `vedic_8x8.v` | 8×8 multiplier built from 4×4 blocks. |
| `vedic_div_8.v` | 8-bit divider based on the Paravartya-Yojayet sutra, producing an 8-bit quotient and remainder. |
| `alu_vedic_wrapper.v` | Registers the inputs (`a_in`, `b_in`, `opcode_in`) and outputs with an asynchronous active-high reset, so the design has a clock for timing analysis. |
| `alu_vedic_wrapper1.v` | `TODO: describe the difference from alu_vedic_wrapper.v.` |
| `constraints_vedic.xdc` | Timing and pin constraints used for implementation. |
| `tb_alu_vedic.v` | Testbench for functional verification. |

---

## 🔬 Simulation & Verification

`tb_alu_vedic.v` applies test vectors to the ALU and checks the outputs in the Vivado simulator.

> **TODO:** List what the testbench covers (operations tested, corner cases such as multiply by zero, divide-by-zero, maximum values).

To run it, set `tb_alu_vedic` as the simulation top and select **Run Behavioral Simulation**.

> **TODO:** Add a waveform screenshot, for example `![Simulation Waveform](Simulation_Waveform.png)`.

---

## 🧩 RTL & Schematic Design

### 1. Elaborated Design
The elaborated design provides an initial representation of the RTL structure.

![Elaborated Design](Synt_Elaborated_Design.png)

### 2. RTL Schematic
The RTL schematic illustrates the logical structure of the designed ALU.

![RTL Schematic](Linter_Schematic.png)

### 3. Synthesized Design
The synthesized schematic represents the hardware structure generated after RTL synthesis.

![Synthesized Design](Synt_Schematic.png)

### 4. Implemented Design
The implemented design shows the result of the FPGA implementation process.

![Implemented Design](implemented_Design.png)

---

## 📊 FPGA Resource Utilization

### LUT Utilization Summary
![LUT Utilization Summary](LUT_Utilization_summary.png)

### LUT Utilization Hierarchy
![LUT Utilization Hierarchy](LUT_Utilization_Hierarchy.png)

The ALU core (`alu_vedic`) accounts for 308 of the 309 LUTs and uses no flip-flops. All 40 flip-flops belong to the wrapper's input and output registers.

---

## ⏱️ Timing Analysis

![Timing Summary](Design%20Timing%20Summary.png)

---

## ⚡ Power Analysis

![Power Summary](Power_Summary.png)

### Summary of Results

| Metric | Value |
|--------|-------|
| Slice LUTs | 309 / 32,600 (0.95%) |
| Slice Registers (FF) | 40 / 65,200 (0.06%) |
| Slices | 103 / 8,150 |
| Bonded IOBs | 42 / 210 (20.00%) |
| Global clock buffers (BUFGCTRL) | 1 / 32 |
| Worst Negative Slack (WNS) | 71.726 ns |
| Total on-chip power | 0.093W |

---

## 📁 Repository Structure

```text
Vedic-ALU-using-Vivado/
│
├── alu_vedic.v
├── alu_vedic_wrapper.v
├── alu_vedic_wrapper1.v
├── vedic_2x2.v
├── vedic_4x4.v
├── vedic_8x8.v
├── vedic_div_8.v
├── tb_alu_vedic.v
├── constraints_vedic.xdc
│
├── Design Timing Summary.png
├── implemented_Design.png
├── LUT_Utilization_Hierarchy.png
├── LUT_Utilization_summary.png
├── Linter_Schematic.png
├── Power_Summary.png
├── Synt_Elaborated_Design.png
├── Synt_Schematic.png
│
└── README.md
```

---

## 🚀 How to Run the Project

1. Clone this repository:
   ```bash
   git clone https://github.com/Sankettt69/Vedic-ALU-using-Vivado.git
   ```
2. Open Vivado and create a new RTL project.
3. Add all `.v` files as design sources, `tb_alu_vedic.v` as the simulation source, and `constraints_vedic.xdc` as the constraints file.
4. Set `alu_vedic_wrapper1` as the design top and `tb_alu_vedic` as the simulation top.
5. Run **Behavioral Simulation**.
6. Run **Synthesis** and **Implementation**.
7. Open the timing, utilization, and power reports.

---

## 📚 Key Learning Outcomes

- Applying Vedic mathematics to digital arithmetic hardware.
- Building hierarchical Verilog designs (2×2 → 4×4 → 8×8).
- Implementing status flags: zero, carry, overflow, and valid.
- Writing timing constraints in XDC.
- Using Vivado for simulation, synthesis, and implementation.
- Analyzing FPGA resource utilization, timing, and power.

---

## 🔮 Future Improvements

- Compare against a conventional array-multiplier ALU on area, delay, and power.
- Pipeline the multiplier and divider to improve timing.
- Extend the testbench with randomized and exhaustive testing.
- Use the unused opcodes (`1011`, `1100`) for new operations.
- Deploy on a physical FPGA board.

---

## 👨‍💻 Author

**Sanket**
GitHub: [@Sankettt69](https://github.com/Sankettt69)

---

⭐ If you find this project useful, consider giving the repository a star!
