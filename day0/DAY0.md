# Day 0 – Environment Setup and Verification

**Project:** I2 – 16550-Compatible UART with FIFO  
**Platform:** AMD Vivado ML Standard 2025.2  
**Target FPGA:** XC7Z010-CLG400-1  
**HDL:** Verilog  
**Simulator:** Vivado XSim

## 1. Development Environment

The following tools were installed and configured:

| Tool | Version / Details | Status |
|---|---|---|
| AMD Vivado | 2025.2 | Verified |
| FPGA device support | Zynq-7000 | Verified |
| Python | 3.14.6 | Installed |
| pip | 26.1.2 | Installed |
| pySerial | 3.5 | Installed |
| Git | 2.56.1.windows.2 | Installed |

## 2. FPGA Device Verification

Created a test Vivado project and verified that the assigned FPGA device was recognised.

- Device: XC7Z010-CLG400-1
- Product family: Zynq-7000
- Target language: Verilog
- Target simulator: Vivado Simulator

## 3. Verilog Compilation and Simulation

Created a simple AND-gate module to verify the Verilog and simulation workflow.

**Design under test:**

```verilog
module day0_test(
    input a,
    input b,
    output y
);

assign y = a & b;

endmodule
```

A testbench was created to apply all four possible input combinations.

| a | b
