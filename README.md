# ssa-iitb-winter26-i2-uart16550

SSA IIT Bombay Winter Project – I2 UART implementation and specification.

## Authors

- Ansh Mankar

## Project Summary

This project aims to develop a 16550-compatible UART with 16-byte transmit and receive FIFOs targeting the AMD Zynq-7000 FPGA (XC7Z010-CLG400-1). The implementation will follow the PC16550D register programming model and support configurable baud rates, interrupt handling, serial communication and internal loopback.

## Requirements and Tools

| Component | Details |
|---|---|
| FPGA target | XC7Z010-CLG400-1 |
| Development environment | AMD Vivado ML Standard 2025.2 |
| HDL | Verilog |
| Simulator | Vivado XSim |
| Host language | Python 3.14.6 |
| Serial communication library | pySerial 3.5 |

## Reproducing Results

The basic Day-0 Verilog simulation was performed using Vivado XSim.

The complete project rebuild and simulation commands will be documented here once the RTL and automated testbench flow are established.

## Results

| Verification item | Status |
|---|---|
| Vivado installation | Passed |
| FPGA device recognition | Passed |
| Basic Verilog compilation | Passed |
| AND-gate behavioural simulation | Passed |
| UART functionality | Not yet implemented |
| UART interrupt verification | Not yet implemented |
| Timing analysis | Pending |

## Repository Structure

```text
.
├── spec/
├── day0/
│   ├── DAY0.md
│   └── screenshots/
├── README.md
└── LICENSE
```

## Licence

- Source code, RTL, scripts and testbenches: Apache License 2.0.
- Project specification, report and figures: Creative Commons Attribution 4.0 (CC BY 4.0).
- Third-party materials retain their original licences.

## Demo

No UART demonstration is available yet. The demonstration link will be added after implementation and verification.

## AI Use Disclosure

AI tools, including ChatGPT, are being used as supplementary assistance during project preparation and development.

The assistance included:

- Understanding project requirements and the 16550 UART architecture.
- Reviewing and refining the project specification.
- Troubleshooting Vivado setup and simulation issues.
- Assisting with documentation and repository organisation.

All AI-generated technical suggestions are reviewed and checked against the project handbook, relevant datasheets and simulation results. Design decisions, RTL implementation, verification and final technical conclusions remain the responsibility of the project author.
