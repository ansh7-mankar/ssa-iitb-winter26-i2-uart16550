# SSA IIT Bombay Winter Project — I-2 UART16550

## Authors
Ansh Mankar

## Project Summary
This project implements a UART using a 16550-style register programming model in Verilog. The design includes a baud-rate generator, transmitter, receiver, FIFOs, register interface and internal loopback. It targets an AMD Zynq-7000 device and uses Vivado XSim for simulation.

## Requirements and Tool Versions

| Parameter | Configuration |
|---|---|
| FPGA target | AMD Zynq-7000 |
| Device | `xc7z010clg400-1` |
| HDL | Verilog |
| Simulator | AMD Vivado XSim |
| Vivado version | 2025.2 |
| Clock target | 100 MHz (timing closure not established) |

## Reproducing Results
The RTL and individual Verilog testbenches are provided in this repository. Add the files under `rtl/` as design sources and select the required testbench under `tb/` as the simulation top in Vivado XSim.

A clean-clone, one-command regression flow has not yet been verified.

## Verification Results

| Test | Functionality | Status |
|---|---|---|
| T01 | Reset behaviour | Previously reported passed |
| T02 | Register read/write | Previously reported passed |
| T03 | DLAB and divisor latch | Previously reported passed |
| T04 | UART initialization | Previously reported passed |
| T05 | Transmitter | Previously reported passed |
| T06 | Receiver | Previously reported passed |
| T07 | Parity | Previously reported passed |
| T08 | Framing and break | Partially verified |
| T09 | 100-byte internal loopback burst | Passed: 100/100 bytes, zero errors |
| T10 | FIFO full/overrun | Partially verified |
| T11–T15 | Interrupts and trigger-level extensions | Not established |
| T16 | Timing and implementation | Not established |

The 10,000-byte echo test at two baud rates and physical FPGA validation have not been established.

Raw Vivado transcripts were not retained. Previously reported results are identified as such; unverified tests are not claimed as passed.

## Repository Structure

```text
.
├── day0/
├── rtl/
├── tb/
├── spec/
├── results/
├── report/
├── LICENSE
└── README.md
```

## Licence
RTL, scripts and testbenches are provided under Apache License 2.0. Project-authored specification, report and figures are provided under CC BY 4.0.

## Demo
Live demonstration can be provided.

## AI Use Disclosure
AI assistance was used for specification interpretation, RTL development, testbench development, debugging and documentation. The project author is responsible for reviewing and validating the submitted work.
