# 32-bit Single-Cycle RISC-V Processor — RTL-to-GDSII Implementation (90 nm)

![HDL](https://img.shields.io/badge/HDL-Verilog--2001-blue)
![Technology](https://img.shields.io/badge/Tech%20Node-90nm%20gsclib090-orange)
![Tools](https://img.shields.io/badge/EDA-Cadence%20NCLaunch%20%7C%20Genus%20%7C%20Innovus-red)
![DRC](https://img.shields.io/badge/DRC%20%26%20Connectivity-0%20Violations-brightgreen)

End-to-end **RTL-to-GDSII** ASIC implementation of a **32-bit single-cycle RISC-V (RV32I subset)** processor (`riscvsingle`), carried from synthesisable Verilog-2001 RTL through functional verification, logic synthesis, physical design, multi-corner (`slow.lib` vs. `fast.lib`) static timing analysis, physical verification, and GDSII stream-out using the **Cadence EDA toolchain** on the **90 nm `gsclib090`** standard-cell library.

> **Reference Architecture:** David Harris & Sarah Harris, *Digital Design and Computer Architecture: RISC-V Edition* (Section 7.6)

---

## Table of Contents
1. [Headline Results](#headline-results)
2. [RTL-to-GDSII Flow & Architecture](#rtl-to-gdsii-flow--architecture)
3. [Repository Structure](#repository-structure)
4. [Functional Verification (NCLaunch / SimVision)](#functional-verification-nclaunch--simvision)
5. [Logic Synthesis (Cadence Genus 21.14)](#logic-synthesis-cadence-genus-2114)
6. [Physical Implementation (Cadence Innovus 21.15)](#physical-implementation-cadence-innovus-2115)
7. [Comparative Corner Study (`slow.lib` vs. `fast.lib`)](#comparative-corner-study-slowlib-vs-fastlib)
8. [How to Run Simulation](#how-to-run-simulation)
9. [Key Engineering Takeaways](#key-engineering-takeaways)

---

## Headline Results

| Stage | Tool | Key Result |
| :--- | :--- | :--- |
| **Functional Simulation** | Cadence NCLaunch / SimVision | Self-checking 21-instruction test passed (`Mem[100] = 25` at `195 ns`) |
| **Logic Synthesis** | Cadence Genus 21.14 (`slow.lib`) | **3,373 standard cells**, **35,129.243 µm²**, **2.80 mW**, `0 ps` slack at **100 MHz** |
| **Pre-Route Timing (`slow.lib`)** | Cadence Innovus 21.15 | Setup WNS **+0.001 ns**, Hold WNS **+0.033 ns**, Density **72.093%** |
| **Detailed Routing (`slow.lib`)** | Innovus NanoRoute | **137,627 µm** wire length, **33,267 vias**, **0.00%** overflow, **0 DRC violations** |
| **Fast-Corner Sign-Off (`fast.lib`)** | Cadence Innovus 21.15 | Setup WNS **+0.602 ns**, Hold WNS **0.000 ns**, **0 DRC**, **0 Connectivity violations**, **GDSII streamed out** |

---

## RTL-to-GDSII Flow & Architecture

The textbook SystemVerilog microarchitecture was re-implemented in clean, synthesisable **Verilog-2001 (IEEE 1364-2001)** across 13 RTL modules supporting 10 RV32I instructions: `add`, `sub`, `and`, `or`, `slt`, `addi`, `lw`, `sw`, `beq`, and `jal`.

<p align="center">
  <img src="screenshots/01_rtl_to_gdsii_flow.png" alt="RTL-to-GDSII Flow" width="85%"/>
</p>

<p align="center">
  <img src="screenshots/02_module_hierarchy.png" alt="Module Hierarchy" width="75%"/>
</p>

Only `riscvsingle` (163 single-bit I/O terminals) and its submodules are synthesised; `top`, `imem`, `dmem`, and `testbench` form the behavioural verification wrapper.

---

## Repository Structure

```text
RISCV-Single-Cycle-RTL-to-GDSII/
├── README.md
├── .gitignore
├── rtl/                                     # 13 synthesisable Verilog-2001 modules
│   ├── riscvsingle.v                        # Synthesised top-level processor core
│   ├── controller.v                         # Main + ALU decoder wrapper & PCSrc logic
│   ├── maindec.v                            # 11-bit latch-free main control decoder
│   ├── aludec.v                             # ALU operation decoder
│   ├── datapath.v                           # PC, register file, ALU, extend, muxes
│   ├── regfile.v                            # 32x32 register file (x0 hardwired to 0)
│   ├── alu.v                                # 32-bit ALU (add, sub, and, or, slt, Zero)
│   ├── extend.v                             # I-, S-, B-, and J-type sign extender
│   ├── adder.v                              # 32-bit ripple/carry adder
│   ├── flopr.v                              # Parameterised async-reset flip-flop
│   ├── flopenr.v                            # Parameterised async-reset flip-flop w/ enable
│   ├── mux2.v                               # Parameterised 2:1 multiplexer
│   └── mux3.v                               # Parameterised 3:1 multiplexer
├── sim/                                     # Simulation testbench & memories
│   ├── top.v                                # Connects riscvsingle core to imem & dmem
│   ├── imem.v                               # 64x32 instruction memory ($readmemh)
│   ├── dmem.v                               # 64x32 data memory
│   ├── testbench.v                          # Self-checking 100 MHz clock/reset testbench
│   └── riscvtest.txt                        # 21-instruction RV32I machine-code program
└── screenshots/                             # All 21 figures from simulation, Genus & Innovus
    ├── 01_rtl_to_gdsii_flow.png
    ├── 02_module_hierarchy.png
    ├── 03_simvision_waveform.png
    ├── 04_genus_schematic.png
    ├── 05_genus_area_report.png
    ├── 06_genus_power_report.png
    ├── 07_power_breakdown_chart.png
    ├── 08_genus_timing_report.png
    ├── 09_innovus_slow_setup_optdesign.png
    ├── 10_innovus_slow_hold_timedesign.png
    ├── 11_routing_wire_via_distribution.png
    ├── 12_innovus_slow_nanoroute_log.png
    ├── 13_innovus_slow_routed_layout.png
    ├── 14_slow_vs_fast_wns_comparison.png
    ├── 15_innovus_fast_nanoroute_log.png
    ├── 16_innovus_fast_timedesign.png
    ├── 17_innovus_fast_optdesign.png
    ├── 18_innovus_fast_routed_layout.png
    ├── 19_innovus_fast_verify_connectivity.png
    ├── 20_innovus_fast_verify_drc.png
    └── 21_innovus_fast_gdsii_streamout.png
```

---

## Functional Verification (NCLaunch / SimVision)

The 21-instruction self-checking test program (`sim/riscvtest.txt`) exercises every supported instruction, including taken/not-taken branches, negative immediates, memory store/load (`Mem[96] = 7`), and jump-and-link (`jal`). At **195 ns**, the core writes `0x19` (`25`) to byte address `0x64` (`100`), triggering `NO ERRORS: Simulation succeeded (Mem[100] = 25)`.

<p align="center">
  <img src="screenshots/03_simvision_waveform.png" alt="SimVision Waveform" width="95%"/>
</p>

---

## Logic Synthesis (Cadence Genus 21.14)

Synthesised against `slow.lib` (`gsclib090`, 90 nm) with a **10.0 ns (100 MHz)** clock period, `0.1 ns` clock uncertainty/transition, `2.0 ns` input/output delays, and `0.05` output load.

- **Cell Count:** `3,373` standard cells (`3,470` nets, `163` terminals)
- **Cell Area:** `35,129.243 µm²` (~10.4 µm² average per cell)
- **Total Power:** `2.80 mW` (`2,798.58 µW` — Registers: **78.08%**, Combinational Logic: **21.92%**, Leakage: **6.91%**)
- **Critical Path:** `Instr[24]` (rising) → `ALUResult[31]` (falling), pure input-to-output combinational path closing at **`0 ps` slack (MET)**

<p align="center">
  <img src="screenshots/04_genus_schematic.png" alt="Genus Gate-Level Schematic" width="85%"/>
</p>

<p align="center">
  <img src="screenshots/07_power_breakdown_chart.png" alt="Power Breakdown" width="70%"/>
</p>

---

## Physical Implementation (Cadence Innovus 21.15)

- **Floorplan:** Square core (`226.49 µm × 221.85 µm`), **70% target utilisation**, `10.15 µm` snapped margins
- **Power Planning:** `Metal3`/`Metal4` core ring (`2 µm` width, `1 µm` spacing), vertical `Metal4` stripes every `20 µm`, and `sroute` standard-cell rails (`Metal1`–`Metal4`)
- **Placement, CTS & Routing:** `placeDesign`, `ccopt_design -cts`, `optDesign`, and `routeDesign` (NanoRoute) closed with **0.00% H/V overflow**, **137,627 µm** total wire length (1.43× HPWL, Metal7–Metal9 completely unused), **33,267 vias**, and **0 DRC violations**.

<p align="center">
  <img src="screenshots/13_innovus_slow_routed_layout.png" alt="Innovus Routed Layout" width="85%"/>
</p>

<p align="center">
  <img src="screenshots/11_routing_wire_via_distribution.png" alt="Wire Length and Via Distribution" width="85%"/>
</p>

---

## Comparative Corner Study (`slow.lib` vs. `fast.lib`)

Repeating the Innovus flow on `fast.lib` with identical constraints and floorplan parameters demonstrated why sign-off requires **both** corners:

| Metric | `slow.lib` (Worst-Case Delay) | `fast.lib` (Best-Case Delay) |
| :--- | :---: | :---: |
| **Setup WNS (All Paths)** | `+0.001 ns` | `+0.602 ns` |
| **Setup WNS (Reg-to-Reg)** | `1.009 ns` | `5.113 ns` |
| **Hold WNS (All Paths)** | `+0.033 ns` | `0.000 ns` |
| **Hold WNS (Reg-to-Reg)** | `0.243 ns` | `0.000 ns` |
| **Placement Density** | `72.093%` | `69.956%` → `84.668%` (post hold-fixing) |
| **Total Vias** | `33,267` | `32,333` (`63.9%` multi-cut) |
| **DRC / Connectivity Violations** | `0` (NanoRoute) | `0` (`verify_drc` & `verifyConnectivity`) |
| **GDSII Stream-Out** | — | Completed |

<p align="center">
  <img src="screenshots/14_slow_vs_fast_wns_comparison.png" alt="Slow vs Fast WNS Comparison" width="85%"/>
</p>

<p align="center">
  <img src="screenshots/20_innovus_fast_verify_drc.png" alt="Verify DRC 0 Violations" width="85%"/>
</p>

---

## How to Run Simulation

### Cadence NCLaunch / Incisive (Linux)
```bash
cd sim/
# Create library mapping
echo "DEFINE worklib ./worklib" > cds.lib
echo "DEFINE WORK worklib" > hdl.var
mkdir -p worklib

# Compile, elaborate, and simulate
ncvlog -work worklib ../rtl/*.v ./imem.v ./dmem.v ./top.v ./testbench.v
ncelab -access +rwc worklib.testbench:module
ncsim worklib.testbench:module
```

### Icarus Verilog (Open-Source Alternative)
```bash
cd sim/
iverilog -o riscv_sim ../rtl/*.v top.v imem.v dmem.v testbench.v
vvp riscv_sim
```

Expected console output:
```text
==================================================
NO ERRORS: Simulation succeeded (Mem[100] = 25)
==================================================
```

---

## Key Engineering Takeaways

1. **Single-Cycle Critical Path is I/O-Bound:** With `2 ns` input and output delays consuming 40% of the `10 ns` cycle, the tightest path (`Instr[24]` → `ALUResult[31]`) sits in the default I/O group rather than register-to-register paths (`>1 ns` margin).
2. **Registers Set the Power Floor:** At **78%** of total power, the `32 × 32` register file and PC dominate energy consumption—making clock gating or a latch-based register file the primary low-power levers.
3. **Corner Trade-Offs Are Real:** `slow.lib` governs setup closure (`+0.001 ns` margin), while `fast.lib` collapses hold margin (`0.243 ns` → `0.000 ns`) and forces hold-fixing buffers that increase placement density by nearly 15 percentage points.
4. **LEF Load Order Matters:** Loading `gsclib090_translated_ref.lef` before `translated`, `tech`, and `macro` resolves `Layer Metal1 is not defined` import errors in Innovus.