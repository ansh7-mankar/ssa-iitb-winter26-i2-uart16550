# I-2: 16550-Compatible UART on an AMD FPGA

**Project:** SSA IIT Bombay Winter Project 2026 – I-2  
**Author:** Ansh Mankar  
**Target device:** AMD Zynq-7000, `xc7z010clg400-1`  
**Clock target:** 100 MHz

## 1. Objective and Scope

The objective was to implement a UART based on the 16550 register convention using Verilog RTL and AMD Vivado/XSim. The design includes a baud-rate generator, transmitter, receiver, FIFO buffering and a memory-mapped register interface.

The intended acceptance criteria include the T01–T16 simulation suite, timing closure at 100 MHz, and reliable data transfer. Physical FPGA validation could not be completed because a board was unavailable.

## 2. Architecture

The design is organised around the following functional blocks:

- **Baud generator:** Generates timing enables for UART transmission and reception.
- **Transmitter:** Serialises bytes into UART frames.
- **Receiver:** Samples incoming serial data and reconstructs bytes.
- **FIFO buffers:** Buffer received and transmitted data.
- **Register interface:** Provides software-visible control and status registers, including divisor-latch access through DLAB.
- **Interrupt output:** Provides the interrupt interface.

The top-level module uses a clock, reset, three-bit register address, eight-bit read/write data, read/write strobes, serial RX/TX and an interrupt output.

## 3. Compatibility

The design follows the 16550-style register organisation, including DLAB-based divisor access and the standard UART data/control register conventions.

It should be described as a **16550-oriented implementation**, not as a fully certified drop-in replacement. Full compatibility requires verification of all register reset values, register side effects, interrupt priorities, FIFO trigger levels and serial-format corner cases against the PC16550D specification.

Any unsupported behaviour or deviation must be documented in `spec/I2_UART_Specification.md`.

## 4. Verification Results

| Test | Functionality | Result |
|---|---|---|
| T01–T04 | Reset, register access, DLAB and initialization | passed |
| T05–T07 | TX, RX and parity | passed |
| T08 | Framing and break detection | Partially verified |
| T09 | 100-byte burst loopback | passed |
| T10 | FIFO full and overrun | Partially verified |
| T11–T15 | Trigger levels, FIFO reset, interrupts and loopback cases | Not established |
| T16 | Random stress and timing-related acceptance | Not established |

### T09: Burst loopback result

A 100-byte burst was tested using internal loopback.

| Metric | Result |
|---|---:|
| Bytes submitted | 100 |
| Bytes received | 100 |
| Errors | 0 |
| Outcome | PASS |

Vivado XSim reported:

`ALL 100 BURST TESTS PASSED`

The raw console transcript was not retained.

The complete T01–T16 regression and the required 10,000-byte test have not been established. These results must not be interpreted as a full acceptance-test pass.

## 5. Timing and Hardware Validation

The target clock requirement is 100 MHz. Timing closure, post-implementation setup/hold results and the unconstrained-path check have not been established.

No physical FPGA board was available for this project. Consequently, the 10,000-byte hardware echo test at 115200 and 230400 baud, and the ILA waveform comparison, were not performed.

## 6. Limitations and Lessons

The implementation achieved a reported 100-byte loopback result with zero errors, alongside earlier reported basic register, TX, RX and FIFO checks.

However, several acceptance requirements remain incomplete: full interrupt verification, integrated FIFO corner cases, the complete stress test, timing closure and hardware validation.

The project highlighted the importance of verifying register side effects, reset values, serial sampling behaviour and interrupt priority—not merely checking that bytes can be transmitted and received.

## 7. Reproducibility and Tools

**Tools:** AMD Vivado ML Standard 2025.2 and XSim.

The RTL, testbench and project files are maintained in the public GitHub repository:

https://github.com/ansh7-mankar/ssa-iitb-winter26-i2-uart16550

The repository's rebuild instructions and verification records should be used to reproduce the available results. A clean-clone Tcl rebuild flow must be included before claiming complete reproducibility.

---

**Report licence:** Creative Commons Attribution 4.0 International (CC BY 4.0).
