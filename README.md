# SSA IIT Bombay Winter Project — I-2 UART16550

## Project Overview

This project implements a UART using a 16550-style register programming model in Verilog.

Implemented modules include:
- Baud-rate generator
- UART transmitter and receiver
- 16-byte TX and RX FIFOs
- Register interface with DLAB support
- Parity generation and checking
- Internal loopback
- Interrupt generation

## Tools and Target

| Parameter | Configuration |
|---|---|
| FPGA target | AMD Zynq-7000 |
| Device | `xc7z010clg400-1` |
| HDL | Verilog |
| Simulator | AMD Vivado XSim |
| Vivado version | 2025.2 |
| Clock assumption | 100 MHz |

The project was developed and verified through simulation. Physical FPGA hardware validation is not claimed.

## Repository Structure

```text
.
├── day0/
├── rtl/
├── tb/
├── spec/
├── results/
├── LICENSE
└── README.md
```

## Verification Status

| Test | Status |
|---|---|
| TX basic test | Passed |
| RX basic test | Passed |
| FIFO test | Passed |
| Register read/write | Passed |
| DLAB and divisor | Passed |
| Standard initialization | Passed |
| Single-byte loopback | Passed |
| Parity checks | Passed |
| Framing and break integration | Partially verified |
| 100-byte burst | Pending corrected testbench rerun |
| Complete 16-test acceptance suite | Not demonstrated |
| 10,000-byte echo at two baud rates | Not demonstrated |
| 100 MHz timing closure | Not demonstrated |
| Physical hardware validation | Not performed |

Only tests with observed successful simulation results are marked as passed.

## Compatibility

The implementation supports a subset of the 16550 register programming model. Complete compatibility with an unmodified PC16550D driver has not been demonstrated. Unsupported and unverified behaviour is not claimed.

## Reproducing Simulations

Open the project in AMD Vivado, add the files under `rtl/` as design sources and the required testbench under `tb/` as simulation sources. Select the relevant testbench and run behavioral simulation using XSim.

## Licence

RTL, scripts and testbenches are provided under Apache License 2.0. Project-authored documentation and specification are provided under CC BY 4.0.

## AI Use Disclosure

AI assistance was used for specification interpretation, RTL development, testbench development, debugging and documentation. The project author is responsible for reviewing and validating the submitted work.
