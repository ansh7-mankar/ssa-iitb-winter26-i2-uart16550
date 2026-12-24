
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
    reg failed = 0;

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

    // Write one byte into the FIFO
    task write_byte;
        input [7:0] data;
        begin
            @(negedge clk);
            din = data;
            wr_en = 1;

            @(negedge clk);
            wr_en = 0;
        end
    endtask

    // Read one byte and check its value
    task read_byte;
        input [7:0] expected;
        begin
            @(negedge clk);
            rd_en = 1;

            @(posedge clk);
            #1;

            if (dout !== expected) begin
                $display("FAIL: Expected %h, received %h",
                         expected, dout);
                failed = 1;
            end else begin
                $display("PASS: Read %h correctly", dout);
            end

            @(negedge clk);
            rd_en = 0;
        end
    endtask

    initial begin

        $display("Starting UART FIFO test");

        // Reset
        repeat (3) @(posedge clk);
        rst = 0;

        @(negedge clk);

        // Test 1: Empty detection
        if (empty && count == 0)
            $display("PASS: FIFO initially empty");
        else begin
            $display("FAIL: FIFO reset state incorrect");
            failed = 1;
        end

        // Test 2: Fill all 16 entries
        for (i = 0; i < 16; i = i + 1)
            write_byte(8'h20 + i);

        if (full && count == 16)
            $display("PASS: FIFO full detection");
        else begin
            $display("FAIL: FIFO did not become full");
            failed = 1;
        end

        // Test 3: Attempt write while full
        write_byte(8'hFF);

        if (full && count == 16)
            $display("PASS: Write while full rejected");
        else begin
            $display("FAIL: FIFO overflow handling incorrect");
            failed = 1;
        end

        // Test 4: Read all 16 bytes in order
        for (i = 0; i < 16; i = i + 1)
            read_byte(8'h20 + i);

        // Test 5: Empty detection after draining
        if (empty && count == 0)
            $display("PASS: FIFO empty after reading all data");
        else begin
            $display("FAIL: FIFO did not become empty");
            failed = 1;
        end

        // Test 6: Attempt read while empty
        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;

        if (empty && count == 0)
            $display("PASS: Read while empty rejected");
        else begin
            $display("FAIL: FIFO underflow handling incorrect");
            failed = 1;
        end

        @(negedge clk);
        rd_en = 0;

        // Final result
        if (!failed)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TESTS FAILED");

        $finish;
    end

    // Simulation timeout
    initial begin
        #100000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
