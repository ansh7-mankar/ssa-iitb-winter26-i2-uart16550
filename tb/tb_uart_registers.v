
`timescale 1ns/1ps

module tb_uart_registers;

    reg clk = 0;
    reg rst = 1;

    reg [2:0] addr = 0;
    reg [7:0] wdata = 0;
    wire [7:0] rdata;
    reg wr_stb = 0;
    reg rd_stb = 0;
    wire interrupt;

    wire [7:0] tx_fifo_din;
    wire tx_fifo_wr_en;
    reg tx_fifo_full = 0;
    reg tx_fifo_empty = 1;
    reg tx_busy = 0;

    reg [7:0] rx_fifo_dout = 0;
    reg rx_fifo_empty = 1;
    reg [4:0] rx_fifo_count = 0;
    wire rx_fifo_rd_en;

    wire tx_fifo_reset;
    wire rx_fifo_reset;

    wire [15:0] divisor;
    wire [7:0] lcr_out;
    wire [7:0] mcr_out;

    reg rx_parity_error = 0;
    reg rx_framing_error = 0;
    reg rx_break_error = 0;
    reg rx_overrun_error = 0;

    integer failed = 0;

    uart_registers dut (
        .clk(clk), .rst(rst),
        .addr(addr), .wdata(wdata), .rdata(rdata),
        .wr_stb(wr_stb), .rd_stb(rd_stb),
        .interrupt(interrupt),
        .tx_fifo_din(tx_fifo_din),
        .tx_fifo_wr_en(tx_fifo_wr_en),
        .tx_fifo_full(tx_fifo_full),
        .tx_fifo_empty(tx_fifo_empty),
        .tx_busy(tx_busy),
        .rx_fifo_dout(rx_fifo_dout),
        .rx_fifo_empty(rx_fifo_empty),
        .rx_fifo_count(rx_fifo_count),
        .rx_fifo_rd_en(rx_fifo_rd_en),
        .tx_fifo_reset(tx_fifo_reset),
        .rx_fifo_reset(rx_fifo_reset),
        .divisor(divisor),
        .lcr_out(lcr_out),
        .mcr_out(mcr_out),
        .rx_parity_error(rx_parity_error),
        .rx_framing_error(rx_framing_error),
        .rx_break_error(rx_break_error),
        .rx_overrun_error(rx_overrun_error)
    );

    always #5 clk = ~clk;

    task write_reg;
        input [2:0] a;
        input [7:0] d;
        begin
            @(negedge clk);
            addr = a;
            wdata = d;
            wr_stb = 1;
            @(posedge clk);
            #1;
            @(negedge clk);
            wr_stb = 0;
        end
    endtask

    task read_reg;
        input [2:0] a;
        input [7:0] expected;
        begin
            @(negedge clk);
            addr = a;
            rd_stb = 1;
            #1;

            if (rdata !== expected) begin
                $display("FAIL: Register %0d expected %h, got %h",
                         a, expected, rdata);
                failed = failed + 1;
            end else begin
                $display("PASS: Register %0d = %h", a, rdata);
            end

            @(posedge clk);
            #1;
            @(negedge clk);
            rd_stb = 0;
        end
    endtask

    task check;
        input condition;
        input [255:0] message;
        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %0s", message);
                failed = failed + 1;
            end else begin
                $display("PASS: %0s", message);
            end
        end
    endtask

    initial begin
        $display("Starting UART register self-checking test");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // T01: Reset values
        read_reg(1, 8'h00);
        read_reg(3, 8'h00);
        read_reg(4, 8'h00);
        read_reg(5, 8'h60);
        read_reg(6, 8'h00);
        read_reg(7, 8'h00);

        check(divisor == 16'h0000, "Reset divisor is zero");

        // T02: Scratch register read/write
        write_reg(7, 8'hA5);
        read_reg(7, 8'hA5);

        // IER read/write
        write_reg(1, 8'h07);
        read_reg(1, 8'h07);

        // T03: DLAB banking and divisor
        write_reg(3, 8'h80);
        write_reg(0, 8'h36);
        write_reg(1, 8'h12);

        read_reg(0, 8'h36);
        read_reg(1, 8'h12);

        check(divisor == 16'h1236, "DLL and DLM form divisor");

        write_reg(3, 8'h03);
        read_reg(3, 8'h03);
        read_reg(1, 8'h07);

        // TX FIFO write
        write_reg(0, 8'hA5);
        check(tx_fifo_wr_en, "TX FIFO write enable asserted");
        check(tx_fifo_din == 8'hA5, "TX FIFO receives correct data");

        // TX FIFO full: write must be rejected
        tx_fifo_full = 1;
        write_reg(0, 8'h5A);
        check(!tx_fifo_wr_en, "TX FIFO full prevents write");
        tx_fifo_full = 0;

        // T12: FIFO reset pulses
        write_reg(2, 8'h07);
        check(rx_fifo_reset, "RX FIFO reset pulse asserted");
        check(tx_fifo_reset, "TX FIFO reset pulse asserted");

        @(posedge clk);
        #1;
        check(!rx_fifo_reset && !tx_fifo_reset,
              "FIFO reset signals return low");

        // Enable FIFO, trigger level 8
        write_reg(2, 8'h81);

        // T11: Receive trigger level 1
        write_reg(2, 8'h01);
        rx_fifo_empty = 0;
        rx_fifo_count = 1;
        write_reg(1, 8'h01);
        #1;
        read_reg(2, 8'hC4);

        // Trigger level 4
        write_reg(2, 8'h41);
        rx_fifo_count = 3;
        #1;
        read_reg(2, 8'hC1);
        rx_fifo_count = 4;
        #1;
        read_reg(2, 8'hC4);

        // Trigger level 8
        write_reg(2, 8'h81);
        rx_fifo_count = 7;
        #1;
        read_reg(2, 8'hC1);
        rx_fifo_count = 8;
        #1;
        read_reg(2, 8'hC4);

        // Trigger level 14
        write_reg(2, 8'hC1);
        rx_fifo_count = 13;
        #1;
        read_reg(2, 8'hC1);
        rx_fifo_count = 14;
        #1;
        read_reg(2, 8'hC4);

        // T13: Line status interrupt has priority over RDA
        rx_overrun_error = 1;
        write_reg(1, 8'h05);
        #1;
        read_reg(2, 8'hC6);
        check(interrupt, "Line status interrupt asserted");

        // Parity, framing and break status bits
        rx_overrun_error = 0;
        rx_parity_error = 1;
        #1;
        read_reg(5, 8'h05);

        rx_parity_error = 0;
        rx_framing_error = 1;
        #1;
        read_reg(5, 8'h09);

        rx_framing_error = 0;
        rx_break_error = 1;
        #1;
        read_reg(5, 8'h11);

        // RBR read must request RX FIFO pop
        rx_break_error = 0;
        rx_fifo_dout = 8'h3C;
        rx_fifo_empty = 0;

        @(negedge clk);
        addr = 0;
        rd_stb = 1;
        #1;
        check(rdata == 8'h3C, "RBR returns RX FIFO data");

        @(posedge clk);
        #1;
        check(rx_fifo_rd_en, "RBR read requests RX FIFO pop");

        @(negedge clk);
        rd_stb = 0;

        // T13: THRE interrupt
        rx_fifo_empty = 1;
        rx_fifo_count = 0;
        write_reg(1, 8'h02);
        tx_fifo_empty = 1;
        tx_busy = 0;
        #1;
        read_reg(2, 8'hC2);
        check(interrupt, "THRE interrupt asserted");

        // THRE must clear when transmitter is busy
        tx_busy = 1;
        #1;
        read_reg(2, 8'hC1);
        check(!interrupt, "THRE interrupt clears while TX busy");

        // T15: Loopback mode and modem status
        tx_busy = 0;
        write_reg(4, 8'h10);
        read_reg(4, 8'h10);
        read_reg(6, 8'h00);

        if (failed == 0)
            $display("ALL REGISTER TESTS PASSED");
        else
            $display("REGISTER TESTS FAILED: %0d errors", failed);

        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
