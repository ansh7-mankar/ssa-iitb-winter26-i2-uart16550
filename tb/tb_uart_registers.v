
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
        .clk(clk),
        .rst(rst),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .wr_stb(wr_stb),
        .rd_stb(rd_stb),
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
                $display("FAIL: Address %0d expected %h, got %h",
                         a, expected, rdata);
                failed = failed + 1;
            end else begin
                $display("PASS: Address %0d read %h", a, rdata);
            end

            @(posedge clk);
            #1;

            @(negedge clk);
            rd_stb = 0;
        end
    endtask

    initial begin

        $display("Starting UART register test");

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Reset values
        read_reg(3, 8'h00);
        read_reg(4, 8'h00);
        read_reg(5, 8'h60);
        read_reg(6, 8'h00);
        read_reg(7, 8'h00);

        // Scratch register
        write_reg(7, 8'hA5);
        read_reg(7, 8'hA5);

        // IER
        write_reg(1, 8'h07);
        read_reg(1, 8'h07);

        // DLAB enable
        write_reg(3, 8'h80);

        // DLL and DLM
        write_reg(0, 8'h36);
        write_reg(1, 8'h00);
        read_reg(0, 8'h36);
        read_reg(1, 8'h00);

        if (divisor == 16'h0036)
            $display("PASS: Divisor assembled correctly");
        else begin
            $display("FAIL: Divisor incorrect: %h", divisor);
            failed = failed + 1;
        end

        // DLAB disable
        write_reg(3, 8'h03);
        read_reg(3, 8'h03);

        // MCR
        write_reg(4, 8'h10);
        read_reg(4, 8'h10);

        // FIFO control: enable FIFO, trigger level 8
        write_reg(2, 8'h81);

        // RDA interrupt: IER bit 0
        write_reg(1, 8'h01);
        rx_fifo_empty = 0;
        rx_fifo_count = 8;

        #1;

        if (interrupt && rdata !== 8'h04) begin
            // Interrupt is checked through IIR below.
        end

        read_reg(2, 8'hC4);

        // RLS must have priority over RDA
        rx_overrun_error = 1;
        write_reg(1, 8'h05);
        #1;

        read_reg(2, 8'hC6);

        if (interrupt)
            $display("PASS: Interrupt asserted");
        else begin
            $display("FAIL: Interrupt not asserted");
            failed = failed + 1;
        end

        // Disable errors and test THRE
        rx_overrun_error = 0;
        rx_fifo_empty = 1;
        rx_fifo_count = 0;

        write_reg(1, 8'h02);
        tx_fifo_empty = 1;
        tx_busy = 0;

        #1;
        read_reg(2, 8'hC2);

        if (!failed)
            $display("ALL REGISTER TESTS PASSED");
        else
            $display("REGISTER TESTS FAILED: %0d errors", failed);

        $finish;
    end

    initial begin
        #100000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
