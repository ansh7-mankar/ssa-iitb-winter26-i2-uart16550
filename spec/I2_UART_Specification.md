# I2 – 16550-Compatible UART

**SSA IIT Bombay Winter Project**  
**Week 1 – Specification**

## 1. Introduction

**Implementation Platform and Scope**

The project will be developed using AMD Vivado ML Standard and XSim, targeting an Artix-7 or Zynq-7000 FPGA. The design will follow the complete RTL development flow, including simulation, synthesis, implementation, timing analysis and hardware validation.

If physical board access is unavailable, the simulation fallback specified in the project handbook will be followed, and the limitation will be documented in the final report.

## 2. Register Map

The UART has eight register addresses, selected using a 3-bit address bus. Some registers share the same address. Their accessibility depends on the Divisor Latch Access Bit (DLAB), which is bit 7 of the Line Control Register.

| Offset | DLAB | Register | Access | Reset value |
|---|---|---|---|---|
| 0 | 0 | RBR | Read | N/A |
| 0 | 0 | THR | Write | N/A |
| 0 | 1 | DLL | Read/Write | 0x00 |
| 1 | 0 | IER | Read/Write | 0x00 |
| 1 | 1 | DLM | Read/Write | 0x00 |
| 2 | X | IIR | Read | 0x01 |
| 2 | X | FCR | Write | 0x00 |
| 3 | X | LCR | Read/Write | 0x00 |
| 4 | X | MCR | Read/Write | 0x00 |
| 5 | X | LSR | Read | 0x60 |
| 6 | X | MSR | Read | xxxx0000 |
| 7 | X | SCR | Read/Write | 0x00 |

**Reset-value design decisions**

The DLL, DLM and SCR reset values are selected as 0x00 for this implementation. These values are explicitly documented design choices where the reference specification does not mandate a reset value. The divisor latch can subsequently be programmed through the DLAB-controlled register interface. The scratch register remains fully readable and writable.

### 2.1 Register descriptions and important bits

**RBR and THR – Receiver Buffer and Transmitter Holding Registers**

RBR is used to read received data, while THR is used to write data for transmission. Both are connected to their respective FIFOs.

**DLL and DLM – Divisor Latches**

These two registers store the baud-rate divisor. DLL contains the lower eight bits and DLM contains the upper eight bits. They are accessed when DLAB is set.

**IER – Interrupt Enable Register**

The following three interrupt sources need to be supported:

| Bit | Description |
|---|---|
| 0 | Received Data Available interrupt enable |
| 1 | Transmitter Holding Register Empty interrupt enable |
| 2 | Receiver Line Status interrupt enable |

Reset value: `0x00`.

**IIR – Interrupt Identification Register**

IIR indicates whether an interrupt is pending and identifies its source. It also reports FIFO status.

Reset value: `0x01`.

**FCR – FIFO Control Register**

FCR controls FIFO operation. Its important controls include FIFO enable, receive FIFO reset, transmit FIFO reset and receive trigger-level selection.

| Bits 7–6 | Receive trigger level |
|---|---|
| 00 | 1 byte |
| 01 | 4 bytes |
| 10 | 8 bytes |
| 11 | 14 bytes |

Reset value: `0x00`.

**LCR – Line Control Register**

LCR controls the serial data format and register banking.

| Bit(s) | Function |
|---|---|
| 1–0 | Word length selection |
| 2 | Stop-bit selection |
| 3 | Parity enable |
| 4 | Even parity selection |
| 5 | Stick parity |
| 6 | Break control |
| 7 | DLAB |

The baseline project requires 8 data bits, no/even/odd parity and one stop bit.

Reset value: `0x00`.

**MCR – Modem Control Register**

MCR contains the loopback control bit. The other modem-control signals only need the readback behaviour specified in the original brief.

Reset value: `0x00`.

**LSR – Line Status Register**

LSR provides information about received data and transmitter status. It also reports transmission and reception errors.

| Bit | Function |
|---|---|
| 0 | Data Ready |
| 1 | Overrun Error |
| 2 | Parity Error |
| 3 | Framing Error |
| 4 | Break Interrupt |
| 5 | Transmitter Holding Register Empty |
| 6 | Transmitter Empty |
| 7 | FIFO Error |

Reset value: `0x60`.

**MSR – Modem Status Register**

In loopback mode, MSR reflects the appropriate MCR signals. External modem inputs are outside the required scope.

Reset value: `xxxx0000`.

**SCR – Scratch Register**

SCR is an 8-bit general-purpose read/write register used for testing the register interface.

Reset value: `0x00`.

The scratch register is initialised to zero during reset and supports normal read and write operations.
## 3. FIFO Requirements

The UART is expected to have two independent FIFOs:

- A 16-byte receive FIFO.
- A 16-byte transmit FIFO.

The receive FIFO must support trigger levels of 1, 4, 8 and 14 bytes. These levels are selected through FCR.

If another byte arrives when the receive FIFO is already full, the UART must indicate an overrun error. The existing 16 bytes should remain intact.

## 4. Serial Communication Format

| Parameter | Required configuration |
|---|---|
| Data bits | 8 |
| Parity | None, even or odd |
| Stop bits | 1 |
| Bit order | Least significant bit first |
| Loopback | Supported |

Support for 5–7 data bits and two stop bits is listed as an extension in the original brief, rather than a baseline requirement.

## 5. Baud-Rate Calculation

The 16550 uses the following relationship between the input clock, baud rate and divisor:

**Divisor = Input Clock / (16 × Baud Rate)**

For the 100 MHz clock specified in the original project brief, the expected values are:

| Baud rate | Divisor | Actual baud rate | Error |
|---|---:|---:|---:|
| 115200 | 54 | 115741 | +0.47% |
| 230400 | 27 | 231481 | +0.47% |
| 921600 | 7 | 892857 | -3.12% |

The first two baud rates are the original required hardware test configurations. The 921600 baud case is a stretch goal.

## 6. Register Bus Interface

The original specification describes a synchronous bus for accessing the UART registers.

| Signal | Width | Purpose |
|---|---:|---|
| `clk` | 1 bit | System clock |
| `rst` | 1 bit | Synchronous, active-high reset |
| `addr` | 3 bits | Selects one of the eight UART register addresses |
| `wdata` | 8 bits | Data supplied by the master during a write transaction |
| `rdata` | 8 bits | Data returned by the UART during a read transaction |
| `wr_stb` | 1 bit | Active-high write strobe; initiates a register write |
| `rd_stb` | 1 bit | Active-high read strobe; initiates a register read |
| `interrupt` | 1 bit | Active-high interrupt output indicating an enabled pending interrupt |

**Reset behaviour**

The UART uses a synchronous, active-high reset. When `rst` is asserted, the register block and internal control state are reset on the next rising edge of `clk`. The reset values specified in Section 2 apply after reset.

### 6.1 Register bus timing and operation

The UART uses a synchronous, active-high register bus controlled by the system clock.

**Write transaction:**

1. The master places a valid register address and write data on the bus.
2. The master asserts `wr_stb`.
3. On the next rising clock edge, the UART performs the selected register write.
4. The master deasserts `wr_stb` after the transaction.

**Read transaction:**

1. The master places a valid register address on the bus.
2. The master asserts `rd_stb`.
3. The UART presents the selected register data on `rdata` while the address and read strobe are stable.
4. The master samples `rdata` on the rising clock edge.
5. Any read side effect occurs on that same rising edge.
6. The master deasserts `rd_stb` after the transaction.

Both strobes are active-high. Simultaneous assertion of `wr_stb` and `rd_stb` is prohibited. No register operation occurs when both strobes are low.

### 6.2 Register bus timing waveform

The following waveform illustrates the defined single-cycle write and read transactions. Address and write data are stable before the active clock edge. Read data is available before the sampling edge.

```text
Time          T0     T1     T2     T3     T4     T5

CLK       ___/‾‾\___/‾‾\___/‾‾\___/‾‾\___/‾‾\___/‾‾\___

ADDR      -------WRITE-----X---------READ--------------

WR_STB    __________/‾‾‾‾‾‾\___________________________

RD_STB    ________________________/‾‾‾‾‾‾\_____________

WR_DATA   ----X     DATA    X--------------------------

RD_DATA   -------------------------------X VALID X-----
```

A write is committed on the rising edge while wr_stb is asserted. During a read, rdata is valid before the rising edge at which the master samples it. The read operation and any associated side effect occur on that sampling edge.

The waveform represents the internal register bus and is independent of the serial UART TX/RX timing.

## 7. Interrupt Handling

The UART supports three interrupt sources:

1. Receiver Line Status (RLS).
2. Received Data Available (RDA).
3. Transmitter Holding Register Empty (THRE).

The Interrupt Enable Register (IER) controls whether each interrupt source is enabled.

### 7.1 Interrupt Enable Register

| IER bit | Description |
|---|---|
| 0 | Received Data Available interrupt enable |
| 1 | Transmitter Holding Register Empty interrupt enable |
| 2 | Receiver Line Status interrupt enable |

An interrupt source can generate an interrupt only when its corresponding IER bit is set.

### 7.2 Interrupt Identification Register

IIR identifies the highest-priority pending interrupt.

| IIR bits [3:1] | Interrupt source | Priority |
|---|---|---|
| `011` | Receiver Line Status | Highest |
| `010` | Received Data Available | Second |
| `001` | Transmitter Holding Register Empty | Third |
| `111` | No interrupt pending | — |

IIR bit 0 indicates interrupt status:
- `0`: An interrupt is pending.
- `1`: No interrupt is pending.

### 7.3 Interrupt Generation and Clearing

| Interrupt source | Generation condition | Clearing condition |
|---|---|---|
| Receiver Line Status | An enabled receiver error occurs, including overrun, parity, framing or break error. | Reading the Line Status Register (LSR). |
| Received Data Available | The RX FIFO occupancy reaches or exceeds the selected receive trigger level. | Reading received data until the FIFO occupancy falls below the selected trigger level. |
| Transmitter Holding Register Empty | The TX FIFO becomes empty while the THRE interrupt is enabled. | Writing data into the transmit FIFO or reading IIR to acknowledge the interrupt. |

### 7.4 Interrupt Priority and Output

The priority order is:

**Receiver Line Status > Received Data Available > Transmitter Holding Register Empty**

When multiple enabled interrupt conditions are pending simultaneously, IIR reports only the highest-priority interrupt. Lower-priority conditions remain pending until their respective clearing conditions are satisfied.

The active-high `interrupt` output is asserted whenever at least one enabled interrupt source is pending. It is deasserted when no enabled interrupt condition remains pending.

## 8. Loopback Operation

The UART must support an internal loopback mode controlled through MCR.

When loopback is enabled, transmitted data is internally routed back to the receiver. This allows the transmit and receive paths to be tested without requiring an external serial connection.

The transmit output remains high during loopback, and modem status signals reflect the corresponding control-register bits as described by the 16550 specification.

## 9. Compatibility with the 16550

The design follows the PC16550D register programming model for the baseline features defined in this specification. The implementation aims to support standard 16550/8250 register access and driver sequences without modification for the implemented feature set.

Compatibility will be evaluated through register-level tests, interrupt-priority tests, FIFO tests, loopback tests and the standard driver sequence in simulation. Any unsupported behaviour or deviation from the PC16550D specification will be documented explicitly in the final compatibility statement.

The required features include:

- Standard register offsets and DLAB-based register banking.
- Baud-rate divisor registers.
- 16-byte transmit and receive FIFOs.
- 8-bit data with no, even or odd parity.
- One stop bit.
- The three required interrupt sources and their priority.
- Internal loopback.

The following features are outside the baseline project scope:

- DMA mode.
- External modem control pins.
- RS-232 line drivers.
- Extended character formats.
- Receive character-timeout interrupt.

Therefore, the design should be considered compatible with the required subset of the 16550 interface. Complete compatibility with an unmodified 16550 driver has not yet been demonstrated.

## 10. Points to Confirm

The following project details are pending confirmation from the project mentors:

1. Exact FPGA development board model and device part number.
2. Availability and access procedure for an online or remote FPGA board.
3. Board-specific clock frequency and pin assignments, once the target board is confirmed.

The register reset values, internal register-bus protocol and baseline UART functionality are defined in this specification and will be used for RTL implementation.

---

**End of Week 1 Specification**
