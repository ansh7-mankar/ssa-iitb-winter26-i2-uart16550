
# I2 — 16550-Compatible UART with FIFOs

**SSA IIT Bombay Winter Project — Winter 2026**

## Project overview

This project implements a UART based on the 16550 programming model, targeting the AMD Zynq-7000 FPGA (`XC7Z010-CLG400-1`).

The design uses Verilog and is developed with AMD Vivado ML Standard 2025.2 and XSim.

### Design features

- 16550-style register interface with DLAB banking.
- Programmable baud-rate divisor.
- 16-byte transmit FIFO and 16-byte receive FIFO.
- 8-bit serial data, least-significant bit first.
- No parity, even parity and odd parity configuration.
- One stop bit.
- Receive-data, transmitter-holding-register-empty and receiver-line-status interrupt sources.
- Internal loopback mode.
- Synchronous, active-high reset.

## Repository structure

```text
.
├── day0/
│   ├── Baud_generator_RTL.png
│   ├── DAY0.md
│   ├── Day0_Simulation.png
│   └── Vivado_Part_Evidence.png
├── rtl/
│   ├── baud_generator.v
│   ├── uart16550.v
│   ├── uart_fifo.v
│   ├── uart_registers.v
│   ├── uart_rx.v
│   └── uart_tx.v
├── spec/
│   └── I2_UART_Specification.md
├── tb/
│   ├── tb_uart16550.v
│   ├── tb_uart_burst.v
│   ├── tb_uart_fifo.v
│   ├── tb_uart_registers.v
│   ├── tb_uart_rx.v
│   └── tb_uart_tx.v
├── report/
│   └── I2_UART_Report.md
├── results/
│   └── VERIFICATION_STATUS.md
├── LICENSE
└── README.md
```

## Development environment

| Component | Version / configuration |
|---|---|
| FPGA target | XC7Z010-CLG400-1 |
| FPGA tool | AMD Vivado ML Standard 2025.2 |
| HDL | Verilog |
| Simulator | Vivado XSim |
| Host Python | Python 3.14.6 |
| pySerial | 3.5 |
| System clock target | 100 MHz |

## Baud-rate configuration

The divisor is calculated using:

\[
D = \frac{f_{\text{clk}}}{16B}
\]

For a 100 MHz clock:

| Baud rate | Divisor | Actual baud rate | Error |
|---|---:|---:|---:|
| 115200 | 54 | 115741 | +0.47% |
| 230400 | 27 | 231481 | +0.47% |
| 921600 | 7 | 892857 | -3.12% |

## Verification

The repository contains six Verilog testbenches covering the UART, transmitter, receiver, register block, FIFO and 100-byte loopback burst.

See [`results/VERIFICATION_STATUS.md`](results/VERIFICATION_STATUS.md) for the verification matrix and evidence status.

Testbench source code is not, by itself, evidence that a test passed. Simulation results are reported only where a result was actually observed.

## Hardware and implementation status

The target device and Vivado environment were configured during Day 0.

Physical FPGA hardware validation, ILA capture, post-implementation timing closure and bitstream rebuild evidence are not included in this repository snapshot.

## Compatibility statement

The design follows the 16550 register programming model for its specified Level 1 functionality. It is not claimed to be a complete drop-in implementation of every PC16550D feature.

Known deviations and unverified behaviours are documented in the project specification and final report.

## AI use disclosure

AI assistance was used for specification review, RTL discussion, testbench development, debugging guidance and documentation preparation.

The project author remains responsible for reviewing the submitted RTL, testbenches, design decisions and results. AI-generated suggestions must not be treated as verified hardware or simulation evidence.

## Licence

RTL, scripts and testbenches: Apache License 2.0.

Project documentation and figures: Creative Commons Attribution 4.0 (CC BY 4.0), except third-party material retaining its original licence.
