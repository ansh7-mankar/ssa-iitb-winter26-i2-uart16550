# I-2 — 16550-Compatible UART with FIFOs

**SSA IIT Bombay Winter Projects 2026**

## Authors

Ansh Mankar

## Project Overview

This project implements a UART based on the industry-standard
16550 programming model, targeting the AMD Zynq-7000 FPGA
(XC7Z010-CLG400-1).

The design is written in Verilog and uses AMD Vivado ML
Standard 2025.2 and XSim for FPGA development and simulation.

The objective is to implement a UART with a standard
16550-compatible register interface, independent 16-byte
transmit and receive FIFOs, configurable serial communication,
and interrupt support.

## Implemented Features

- 16550-style register interface.
- DLAB-controlled register banking.
- Programmable baud-rate divisor.
- 16-byte transmit FIFO.
- 16-byte receive FIFO.
- Eight-bit serial data, LSB first.
- No parity, even parity and odd parity configuration.
- One stop bit.
- Receive-data interrupt.
- Transmitter-holding-register-empty interrupt.
- Receiver-line-status interrupt.
- Internal loopback mode.
- Synchronous, active-high reset.

Implementation does not establish that every feature has
passed verification. Refer to the verification status below.

## Requirements and Tool Versions

| Component | Configuration |
|---|---|
| FPGA target | AMD Zynq-7000 |
| Target part | XC7Z010-CLG400-1 |
| HDL | Verilog |
| FPGA development tool | AMD Vivado ML Standard 2025.2 |
| Simulation | Vivado XSim |
| Host language | Python 3.14.6 |
| Serial communication | pySerial 3.5 |
| Target clock | 100 MHz |

Icarus Verilog can also be used for individual RTL testbench
compilation and simulation.

## Baud-Rate Configuration

The divisor is calculated using:

D = f_clk / (16 × Baud Rate)

For a 100 MHz input clock:

| Baud Rate | Divisor | Actual Baud Rate | Error |
|---|---:|---:|---:|
| 115200 | 54 | 115741 | +0.47% |
| 230400 | 27 | 231481 | +0.47% |
| 921600 | 7 | 892857 | -3.12% |

The first two configurations are the principal baud-rate
targets. The 921600 baud configuration is additionally
documented as a higher-speed configuration.

## Running the Available Transmitter Test

The transmitter testbench can be compiled using Icarus Verilog.

From the repository root, with Icarus Verilog installed:

```powershell
mkdir build -Force
iverilog -g2012 -s tb_uart_tx -o build/tb_uart_tx.vvp rtl/uart_tx.v tb/tb_uart_tx.v
vvp build/tb_uart_tx.vvp
