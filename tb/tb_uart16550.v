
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

    task read_reg;
        input [2:0] register_address;
        output [7:0] data;
        begin
            @(negedge clk);
            addr = register_address;
            rd_stb = 1;

            repeat (2) @(posedge clk);
            #1;
            data = rdata;

            @(negedge clk);
            rd_stb = 0;
        end
    endtask

    initial begin
        $display("Starting UART16550 integrated loopback test");

        // Reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 0;

        check(tx === 1'b1, "TX is idle after reset");
        check(!interrupt, "Interrupt inactive after reset");

        // Configure divisor = 4 and enable loopback
        write_reg(3, 8'h83);
        write_reg(0, 8'h04);
        write_reg(1, 8'h00);
        write_reg(3, 8'h13);

        // Enable FIFO and set RX trigger level to 1
        write_reg(2, 8'h01);

        // Enable received-data interrupt
        write_reg(1, 8'h01);

        // Write A5 to THR
        $display("Writing A5 to THR");
        write_reg(0, 8'hA5);

        // Wait for received data
        timeout_count = 0;

        while (timeout_count < 10000 &&
               dut.rx_fifo_empty) begin
            @(posedge clk);
            timeout_count = timeout_count + 1;
        end

        check(!dut.rx_fifo_empty,
              "Received byte becomes available in RX FIFO");

        if (!dut.rx_fifo_empty) begin

            // Check receive-data interrupt
            #1;
            check(interrupt, "Received-data interrupt asserted");

            // Read received byte
            read_reg(0, received_data);

            check(received_data === 8'hA5,
                  "Loopback received A5 correctly");

            // FIFO should now be empty
            repeat (2) @(posedge clk);
            check(dut.rx_fifo_empty,
                  "RX FIFO empty after reading received byte");

        end

        // Verify TX returns to idle
        timeout_count = 0;

        while (timeout_count < 1000 && tx !== 1'b1) begin
            @(posedge clk);
            timeout_count = timeout_count + 1;
        end

        check(tx === 1'b1, "TX returns to idle");

        if (failed == 0)
            $display("ALL UART16550 LOOPBACK TESTS PASSED");
        else
            $display("UART16550 TESTS FAILED: %0d errors", failed);

        $finish;
    end

    initial begin
        #2000000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
