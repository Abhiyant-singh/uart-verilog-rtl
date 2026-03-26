# UART Transceiver — RTL Design in Verilog HDL

**Author:** Abhiyant Singh
**Institute:** NIT Silchar — M.Tech Microelectronics & VLSI Design
**Tools:** Verilog HDL, Xilinx Vivado 2024

---

## Overview

Full-duplex UART transceiver designed in Verilog HDL using FSM-based architecture. Verified using a self-checking loopback testbench with randomized data and framing error injection.

---

## Features

- FSM-based Transmitter with 3 states: IDLE, SEND, CHECK
- FSM-based Receiver with 3 states: IDLE, WAIT, RECV
- 9600 baud rate with configurable timing parameter
- Center sampling at half bit period for noise immunity
- Framing error detection via STOP bit validation
- Framing error injection for verification
- Self-checking testbench with randomized data
- 11/11 tests passing in Xilinx Vivado 2024

---

## File Structure

```
uart-verilog-rtl/
├── top.v        — UART TX + RX design
├── tb.v         — Self-checking testbench
└── README.md    — This file
```

---

## UART Frame Format

```
IDLE | START | D0 | D1 | D2 | D3 | D4 | D5 | D6 | D7 | STOP | IDLE
  1  |   0   | x  | x  | x  | x  | x  | x  | x  | x  |  1   |  1
```

- Data bits transmitted LSB first
- Each bit held for wait_count clock cycles
- RX samples at center of each bit period

---

## How to Simulate in Vivado

1. Open Xilinx Vivado and create new project
2. Add top.v as design source
3. Add tb.v as simulation source
4. Right click tb → Set as Top
5. Run Behavioral Simulation
6. Type in Tcl Console: run all
7. Check console for PASS/FAIL results

---

## Simulation Results

```
========================================
  UART Testbench - Abhiyant Singh
  NIT Silchar, M.Tech VLSI
========================================

--- Test 1: Normal Transmission ---
PASS | Sent=42  | Rcvd=42  | FrameErr=0
PASS | Sent=165 | Rcvd=165 | FrameErr=0
PASS | Sent=122 | Rcvd=122 | FrameErr=0
PASS | Sent=67  | Rcvd=67  | FrameErr=0
PASS | Sent=166 | Rcvd=166 | FrameErr=0
PASS | Sent=150 | Rcvd=150 | FrameErr=0
PASS | Sent=181 | Rcvd=181 | FrameErr=0
PASS | Sent=51  | Rcvd=51  | FrameErr=0
PASS | Sent=159 | Rcvd=159 | FrameErr=0
PASS | Sent=146 | Rcvd=146 | FrameErr=0

--- Test 2: Framing Error Injection ---
PASS | FrameErr=1 correctly detected!

========================================
  PASSED=11 | FAILED=0
  ALL TESTS PASSED!
========================================
```

---

## Key Interview Points

- Why center sampling? Maximizes noise margin — sample point is furthest from bit transitions
- Why copy data to shift register? External data can change mid-transmission
- What is framing error? STOP bit received as 0 instead of 1 — indicates baud rate mismatch or noise
- Why wait_count cycles per bit? Divides system clock down to baud rate frequency

---

## Skills Demonstrated

Verilog HDL, FSM Design, RTL Design, Digital Design, UART Protocol,
Xilinx Vivado, Behavioral Simulation, Testbench Writing, FPGA Design
