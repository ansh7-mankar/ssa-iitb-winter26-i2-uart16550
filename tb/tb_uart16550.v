
`timescale 1ns/1ps

module tb_uart16550;

    reg clk = 0;
    reg rst = 1;

    reg [2:0] addr = 0;
    reg [7:0] wdata = 0;
    wire [7:0] rdata;

    reg wr_stb = 0;
    reg rd_stb = 0;

    reg rx = 1;
    wire tx;
    wire interrupt;

    integer failed = 0;
    integer timeout_count;

    reg [7:0] received_data;

    uart16550 dut (
        .clk(clk),
        .rst(rst),

        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .wr_stb(wr_stb),
        .rd_stb(rd_stb),

        .rx(rx),
        .tx(tx),

        .interrupt(interrupt)
    );

    always #5 clk = ~clk;

    // Write one register
    task write_reg;
        input [2:0] register_address;
        input [7:0] data;
        begin
            @(negedge clk);
            addr = register_address;
            wdata = data;
            wr_stb = 1;

            @(negedge clk);
            wr_stb = 0;
        end
    endtask

    // Read one register.
    // RBR uses a registered FIFO output, so allow time
    // for the FIFO read operation to complete.
    task read_rbr;
        output [7:0] data;
        begin
            @(negedge clk);
            addr = 3'd0;
            rd_stb = 1;

            repeat (2) @(posedge clk);
            #1;

            data = rdata;

            @(negedge clk);
            rd_stb = 0;
        end
    endtask

    initial begin

        $display("Starting UART16550 loopback test");

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Enable loopback and configure 8 data bits.
        write_reg(3, 8'h83);

        // Divisor = 4 for faster simulation.
        write_reg(0, 8'h04);
        write_reg(1, 8'h00);

        // Disable DLAB, retain 8-bit word length.
        write_reg(3, 8'h03);

        // Enable FIFO and set RX trigger level to 1.
        write_reg(2, 8'h01);

        // Write A5 into THR.
        $display("Writing A5 to THR");
        write_reg(0, 8'hA5);

        // Wait for the byte to be transmitted and received.
        timeout_count = 0;

        while (timeout_count < 10000 &&
               dut.rx_fifo_empty) begin
            @(posedge clk);
            timeout_count = timeout_count + 1;
        end

        if (dut.rx_fifo_empty) begin
            $display("FAIL: No byte received before timeout");
            failed = failed + 1;
        end else begin

            $display("RX FIFO received a byte");

            read_rbr(received_data);

            if (received_data === 8'hA5) begin
                $display("PASS: Loopback received A5 correctly");
            end else begin
                $display("FAIL: Expected A5, received %h",
                         received_data);
                failed = failed + 1;
            end

        end

        if (failed == 0)
            $display("ALL LOOPBACK TESTS PASSED");
        else
            $display("LOOPBACK TESTS FAILED: %0d", failed);

        $finish;
    end

    initial begin
        #2000000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
