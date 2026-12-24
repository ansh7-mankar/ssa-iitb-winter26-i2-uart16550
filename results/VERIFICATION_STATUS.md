
# UART Verification Status

**Project:** I2 — 16550-Compatible UART  
**Target:** XC7Z010-CLG400-1  
**Clock target:** 100 MHz

## 1. Verification summary

The project contains six Verilog testbenches:

| Testbench | Intended coverage |
|---|---|
| `tb_uart16550.v` | Integrated UART loopback |
| `tb_uart_burst.v` | 100-byte back-to-back loopback |
| `tb_uart_fifo.v` | FIFO capacity, ordering, overflow and underflow |
| `tb_uart_registers.v` | Register access, DLAB, FIFO controls and interrupts |
| `tb_uart_rx.v` | Receiver data capture |
| `tb_uart_tx.v` | Transmitter frame generation |

## 2. Results and evidence

| Requirement | Evidence available |
|---|---|---|
| Day-0 Vivado setup | Day-0 screenshots and notes |
| Basic RTL simulation | Day-0 simulation evidence |
| Register map and DLAB | RTL and register testbench |
| 16-byte TX/RX FIFOs | FIFO RTL and testbench |
| TX one-byte operation | TX RTL and testbench |
| RX one-byte operation | RX RTL and testbench |
| Internal loopback | Integrated UART RTL and testbench |
| 100-byte burst | Earlier user-reported XSim result: 100 submitted, 100 received, 0 errors |
| Even and odd parity | RTL configuration and receiver/transmitter testbenches |
| Framing error | Receiver implementation |
| Break detection | Top-level RTL ties `rx_break_error` to `1'b0` |
| FIFO trigger levels | Register logic and register testbench |
| Integrated FIFO overrun | Overrun signal logic |
| Interrupt priority and clearing | Register logic and testbench |
| 10,000-byte random stress | No corresponding verified result available |
| 100 MHz timing closure | No post-implementation timing report available |
| Hardware loopback at 115200 baud | No hardware log available |
| Hardware loopback at 921600 baud | No hardware log available |
| ILA waveform comparison | No ILA capture available |
| Reproducible bitstream rebuild | No completed rebuild script and result available |

## 3. Previously reported simulation result

The 100-byte loopback test was previously reported by the project author to have produced:

| Metric | Reported result |
|---|---:|
| Bytes submitted | 100 |
| Bytes received | 100 |
| Data errors | 0 |

This is a previously reported result. A retained raw XSim log is not available in the current evidence package.

## 4. Expected outcomes

The following are expected verification outcomes, not measured results:

- All 16 FIFO entries must be retained and returned in order.
- A write to a full FIFO must not overwrite existing data.
- An empty FIFO read must not change its occupancy.
- Register accesses must respect DLAB banking.
- Interrupt identification must follow line-status, receive-data and THRE priority.
- The 100-byte loopback sequence must return all bytes in order.
- A 10,000-byte random sequence must return with zero errors for the hardware acceptance test.

## 5. Evidence policy

A test is marked passed only when its result is supported by an observed simulation log, hardware log or other appropriate evidence.

The presence of a testbench or RTL implementation does not establish that the corresponding acceptance criterion has passed.
