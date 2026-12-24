
`timescale 1ns/1ps

module tb_uart_fifo;

    reg clk = 0;
    reg rst = 1;

    reg wr_en = 0;
    reg rd_en = 0;
    reg [7:0] din = 0;

    wire [7:0] dout;
    wire full;
    wire empty;
    wire [4:0] count;

    integer i;
    integer failed = 0;

    uart_fifo dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty),
        .count(count)
    );

    always #5 clk = ~clk;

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

    task write_byte;
        input [7:0] data;
        begin
            @(negedge clk);
            din = data;
            wr_en = 1;

            @(posedge clk);
            #1;
            wr_en = 0;
        end
    endtask

    task read_byte;
        input [7:0] expected;
        begin
            @(negedge clk);
            rd_en = 1;

            #1;
            if (dout !== expected) begin
                $display("FAIL: Expected %h, received %h",
                         expected, dout);
                failed = failed + 1;
            end else begin
                $display("PASS: Read %h correctly", dout);
            end

            @(posedge clk);
            #1;
            rd_en = 0;
        end
    endtask

    initial begin
        $display("Starting UART FIFO self-checking test");

        // Reset
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 0;

        @(posedge clk);
        #1;

        check(empty, "FIFO initially empty");
        check(!full, "FIFO initially not full");
        check(count == 0, "FIFO reset count is zero");

        // Fill all 16 entries
        for (i = 0; i < 16; i = i + 1) begin
            write_byte(8'h20 + i);
            check(count == i + 1, "FIFO count increases after write");
        end

        check(full, "FIFO full detection");
        check(count == 16, "FIFO count reaches 16");

        // Attempt overflow
        write_byte(8'hFF);

        check(full, "FIFO remains full after overflow attempt");
        check(count == 16, "Overflow does not change count");

        // Read all entries in FIFO order
        for (i = 0; i < 16; i = i + 1) begin
            read_byte(8'h20 + i);
            check(count == 15 - i, "FIFO count decreases after read");
        end

        check(empty, "FIFO empty after draining");
        check(count == 0, "FIFO count returns to zero");

        // Attempt underflow
        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;

        check(empty, "FIFO remains empty after underflow attempt");
        check(count == 0, "Underflow does not change count");

        @(negedge clk);
        rd_en = 0;

        // Verify FIFO can be reused after draining
        write_byte(8'hA5);
        check(count == 1, "FIFO accepts data after draining");
        read_byte(8'hA5);
        check(empty, "FIFO empties after reuse");

        // Reset while FIFO contains data
        write_byte(8'h55);

        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        check(empty, "Reset clears FIFO contents");
        check(count == 0, "Reset clears FIFO count");
        check(!full, "Reset clears full flag");

        @(negedge clk);
        rst = 0;

        if (failed == 0)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TESTS FAILED: %0d errors", failed);

        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
