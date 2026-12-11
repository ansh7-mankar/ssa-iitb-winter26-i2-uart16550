# I2 – 16550-Compatible UART Specification

**Project:** SSA IIT Bombay Winter Project  
**Module:** I2 – UART  
**Version:** 1.0  
**Status:** Week 1 Specification

---

## 1. Project Overview

The objective of I2 is to specify a UART (Universal Asynchronous Receiver/Transmitter) whose software-visible register interface follows the standard 16550 programming model.

The design includes:
- A 16550-compatible register map.
- Divisor latches for baud-rate configuration.
- 16-byte transmit and receive FIFOs.
- Configurable serial data format.
- Interrupt identification and handling.
- Internal loopback functionality.

**Current scope note:** Hardware implementation and the Vivado-based FPGA flow have reportedly been removed from the project scope. This document therefore establishes the UART's software-visible specification. The revised implementation and verification requirements must be confirmed with the project mentor.

## 2. Register Map

The UART uses a 3-bit register address, providing eight register offsets. The Divisor Latch Access Bit (DLAB), located at bit 7 of the Line Control Register (LCR), selects between normal registers and divisor latches.

| Offset | DLAB | Register | Access | Reset value |
|---|---|---|---|---|
| 0 | 0 | RBR | Read | N/A |
| 0 | 0 | THR | Write | N/A |
| 0 | 1 | DLL | Read/Write | To be defined |
| 1 | 0 | IER | Read/Write | 0x00 |
| 1 | 1 | DLM | Read/Write | To be defined |
| 2 | X | IIR | Read | 0x01 |
| 2 | X | FCR | Write | 0x00 |
| 3 | X | LCR | Read/Write | 0x00 |
| 4 | X | MCR | Read/Write | 0x00 |
| 5 | X | LSR | Read | 0x60 |
| 6 | X | MSR | Read | xxxx0000 |
| 7 | X | SCR | Read/Write | To be defined |

### 2.1 Register descriptions

**RBR – Receiver Buffer Register**
- Holds received data.
- Reading removes the next available byte from the receive FIFO.

**THR – Transmitter Holding Register**
- Accepts data for transmission.
- Writing places data into the transmit FIFO.

**DLL and DLM – Divisor Latches**
- Store the lower and upper bytes of the baud-rate divisor.
- Accessible when DLAB = 1.

**IER – Interrupt Enable Register**
- Enables receive-data-available interrupt.
- Enables transmitter-holding-register-empty interrupt.
- Enables receiver-line-status interrupt.

**IIR – Interrupt Identification Register**
- Identifies the highest-priority pending interrupt.
- Reports FIFO status.
- Reset value: 0x01.

**FCR – FIFO Control Register**
- Enables FIFO operation.
- Resets receive and transmit FIFOs.
- Selects receive FIFO trigger levels of 1, 4, 8, or 14 bytes.

**LCR – Line Control Register**
- Configures data length.
- Enables and selects parity.
- Configures the stop bit.
- Controls DLAB.

**MCR – Modem Control Register**
- Implements the internal loopback control bit.
- Other modem output bits are limited to readback behaviour.

**LSR – Line Status Register**
- Reports data-ready status.
- Reports overrun, parity, framing and break errors.
- Reports transmitter-holding-register-empty and transmitter-empty status.

**MSR – Modem Status Register**
- Reflects the appropriate MCR signals in loopback mode.
- External modem inputs are outside the required scope.

**SCR – Scratch Register**
- General-purpose 8-bit read/write register.

## 3. FIFO Specification

The UART contains:
- Receive FIFO: 16 bytes.
- Transmit FIFO: 16 bytes.

Required receive FIFO trigger levels:

| Trigger selection | Trigger level |
|---|---:|
| 00 | 1 byte |
| 01 | 4 bytes |
| 10 | 8 bytes |
| 11 | 14 bytes |

The FCR provides FIFO enable and FIFO reset controls.

If the receive FIFO is full, an additional incoming byte must set the overrun error indication.

## 4. Serial Data Format

The required baseline configuration is:

| Parameter | Supported configuration |
|---|---|
| Data bits | 8 |
| Parity | None, even, odd |
| Stop bits | 1 |
| Transmission order | Least significant bit first |
| Loopback | Supported |

Two stop bits and 5–7 data bits are extensions beyond the baseline specification.

## 5. Baud-Rate Configuration

The 16550 baud-rate divisor convention is:

Divisor = Input Clock / (16 × Desired Baud Rate)

For a reference input clock of 100 MHz:

| Desired baud rate | Divisor | Actual baud rate | Error |
|---:|---:|---:|---:|
| 115200 | 54 | 115741 | +0.47% |
| 230400 | 27 | 231481 | +0.47% |
| 921600 (stretch) | 7 | 892857 | -3.12% |

The required original hardware test rates were 115200 and 230400 baud. The 921600 baud configuration is a stretch goal.

**Scope note:** The 100 MHz reference clock and these hardware test targets originate from the original project brief. Their applicability to the revised software-only project should be confirmed.

## 6. Register Bus Interface

The original specification describes a synchronous register bus with:

| Signal | Width | Description |
|---|---:|---|
| Address | 3 bits | Selects one of eight register offsets |
| Write data | 8 bits | Data supplied during a write |
| Read data | 8 bits | Data returned during a read |
| Write strobe | 1 bit | Indicates a write operation |
| Read strobe | 1 bit | Indicates a read operation |
| Interrupt | 1 bit | Indicates a pending enabled interrupt |

### 6.1 Proposed bus transaction convention

The original brief does not fully define strobe polarity, read latency or exact sampling edges. The following is a proposed synchronous convention and must be confirmed before RTL implementation.

**Write transaction:**
1. Address and write data are presented.
2. Write strobe is asserted.
3. The UART samples the address and data on the active clock edge.
4. Write strobe is deasserted.

**Read transaction:**
1. Address is presented.
2. Read strobe is asserted.
3. Read data is made available according to the agreed synchronous read timing.
4. Read strobe is deasserted.


### 6.2 Register Bus Timing Waveform

The following waveform illustrates the proposed synchronous register bus timing. It assumes that write and read strobes are active-high and that transactions are sampled on the rising edge of the clock.

```text

             T0       T1       T2       T3       T4       T5

CLK       ___/‾‾\___/‾‾\___/‾‾\___/‾‾\___/‾‾\___/‾‾\___

ADDR      ----X WRITE X--------X READ X------------------

WR_STB    _________/‾‾‾‾\________________________________

RD_STB    ________________________/‾‾‾‾‾‾‾‾\____________

WR_DATA   ----X DATA X-----------------------------------

RD_DATA   ------------------------------X VALID X--------

```

**Write transaction:**
1. The master places a valid address and write data on the bus.
2. The master asserts `WR_STB`.
3. The UART samples the address and write data on the rising clock edge.
4. The master deasserts `WR_STB`.

**Read transaction:**
1. The master places a valid address on the bus.
2. The master asserts `RD_STB`.
3. The UART makes the selected register's data available.
4. The master samples the read data on the agreed clock edge.
5. The master deasserts `RD_STB`.

**Timing assumptions:** This is a proposed interface convention, not a confirmed timing specification from the original project brief. Read-data latency, sampling edge and strobe duration must be confirmed with the project mentor before implementation.

## 7. Interrupt Specification

The UART supports three required interrupt sources:

1. Receiver Line Status.
2. Received Data Available.
3. Transmitter Holding Register Empty.

The priority order is:

**Receiver Line Status > Received Data Available > Transmitter Holding Register Empty**

The IIR reports the highest-priority pending interrupt. Interrupt generation is controlled by the corresponding IER enable bits.

## 8. Loopback Mode

When the loopback bit in the MCR is enabled:
- Transmitted data is internally routed to the receiver.
- Received data can be checked without an external serial connection.
- The serial transmit output remains high.
- Modem status signals reflect the corresponding MCR bits as defined by the 16550 specification.

## 9. Compatibility Statement

The intended software-visible interface follows the 16550 register programming model.

### Required compatibility features
- Standard register offsets.
- DLAB-based register banking.
- Divisor latch configuration.
- 16-byte transmit and receive FIFOs.
- 8-bit data with no, even or odd parity.
- One stop bit.
- Required interrupt sources and priority.
- Internal loopback.

### Known deviations and exclusions
- DMA functionality is excluded.
- External modem control input/output pins are excluded.
- RS-232 line drivers are excluded.
- Extended character formats and character-timeout interrupt are not part of the baseline.
- Exact bus timing remains subject to confirmation.
- Full compatibility with an unmodified 16550 driver has not yet been verified.

The design should be described as **16550-compatible within the implemented register and feature subset**, rather than claiming complete 16550 compatibility.

## 10. Open Items Requiring Mentor Confirmation

1. Final software-only implementation scope.
2. Whether the original register bus remains unchanged.
3. Exact read and write strobe timing.
4. Reset values for DLL, DLM and SCR.
5. Whether the original 100 MHz clock assumption remains relevant.
6. Required software simulation and verification deliverables.

---

**End of Week 1 Specification**
