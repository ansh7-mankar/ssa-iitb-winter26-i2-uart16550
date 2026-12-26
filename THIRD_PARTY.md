# Third-Party Software and Attribution

**Project:** I-2 — 16550-Compatible UART with FIFOs  
**Organisation:** SSA IIT Bombay Winter Projects 2026

## 1. Overview

This document identifies third-party software, development tools, standards and references used during the development of this project.

The project RTL and testbenches are maintained in this repository. External tools are used for development, compilation, simulation and verification.

## 2. Development Tools

| Tool | Purpose | Licence / Ownership |
|---|---|---|
| AMD Vivado ML Standard 2025.2 | FPGA development, synthesis and implementation | AMD proprietary software |
| AMD XSim | Verilog simulation | AMD proprietary software |
| Icarus Verilog | Optional Verilog compilation and simulation | GNU GPL |
| GTKWave | Optional simulation waveform inspection | GNU GPL |

The availability and use of third-party tools are subject to their respective licensing terms.

## 3. Software Dependencies

| Dependency | Version | Purpose |
|---|---|---|
| Python | 3.14.6 | Supporting scripts and development utilities |
| pySerial | 3.5 | Serial communication utilities |
| Git | External installation | Version control |

Python and pySerial are development dependencies. They are not required for the synthesizable UART RTL itself.

## 4. Technical Standards and References

The design uses the 16550 UART programming model as its principal technical reference.

Relevant concepts include:

- Standard UART register offsets.
- Divisor latch access through DLAB.
- Transmit and receive FIFO operation.
- Interrupt identification and prioritisation.
- Serial framing and parity configuration.

The design is intended to implement the baseline functionality defined in the project's own specification. Complete compatibility with every 16550 implementation is not claimed.

## 5. Third-Party Source Code

No external RTL source files or third-party HDL libraries are intentionally included as dependencies of the submitted UART implementation.

The project RTL and testbenches are maintained as project source files.

If third-party source code is incorporated in a future revision, its original attribution and applicable licence information will be documented here.

## 6. AI-Assisted Development

ChatGPT by OpenAI was used as a supplementary development assistant for specification discussions, RTL explanations, testbench development, debugging guidance and documentation.

AI-generated suggestions were subject to review by the project author.

Additional details are maintained in `AI_USE.md`.

## 7. Licensing

The project's RTL, testbenches and scripts are distributed under the Apache License 2.0, subject to the terms of `LICENSE`.

Third-party software remains subject to its original licence and terms of use.

Project documentation and figures are subject to the licensing terms described in the README.
