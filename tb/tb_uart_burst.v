
`timescale 1ns/1ps

module tb_uart_burst;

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

    integer tx_i;
    integer rx_i;
    integer sent_count = 0;
    integer received_count = 0;
    integer errors = 0;

    reg [7:0] received_byte;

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

    task write_reg;
        input [2:0] a;
        input [7:0] d;
        begin
            @(negedge clk);
            addr = a;
            wdata = d;
            wr_stb = 1;

            @(negedge clk);
            wr_stb = 0;
            wdata = 0;

            @(negedge clk);
        end
    endtask

    task send_byte;
        input [7:0] d;
        begin
            while (dut.tx_fifo_full)
                @(negedge clk);

            write_reg(3'd0, d);
            sent_count = sent_count + 1;
        end
    endtask

    task read_byte;
        output [7:0] d;
        begin
            while (dut.rx_fifo_empty)
                @(negedge clk);

            @(negedge clk);
            addr = 3'd0;
            rd_stb = 1;

            @(negedge clk);
            rd_stb = 0;

            @(posedge clk);
            #1;
            d = rdata;

            @(negedge clk);
        end
    endtask

    initial begin

        $display("----------------------------------------");
        $display("UART 100-BYTE BURST SELF-CHECKING TEST");
        $display("----------------------------------------");

        // Reset
        repeat (5) @(negedge clk);
        rst = 0;

        repeat (3) @(negedge clk);

        // Configure divisor = 4
        write_reg(3'd3, 8'h80);
        write_reg(3'd0, 8'h04);
        write_reg(3'd1, 8'h00);

        // 8 data bits, no parity, one stop bit
        write_reg(3'd3, 8'h03);

        // Enable FIFOs
        write_reg(3'd2, 8'h01);

        // Enable internal loopback
        write_reg(3'd4, 8'h10);

        $display("UART configured");
        $display("Starting 100-byte burst");

        fork

            // TRANSMITTER
            begin : TRANSMITTER

                for (tx_i = 0; tx_i < 100; tx_i = tx_i + 1)
                    send_byte(tx_i[7:0]);

                $display("Submitted %0d bytes", sent_count);

            end

            // RECEIVER
            begin : RECEIVER

                for (rx_i = 0; rx_i < 100; rx_i = rx_i + 1) begin

                    read_byte(received_byte);

                    if (received_byte !== rx_i[7:0]) begin
                        errors = errors + 1;

                        $display(
                            "FAIL: Index=%0d Expected=%02h Received=%02h",
                            rx_i, rx_i[7:0], received_byte
                        );
                    end
                    else begin
                        received_count = received_count + 1;

                        if ((rx_i % 10) == 0)
                            $display(
                                "PASS: Byte %0d received (%02h)",
                                rx_i, received_byte
                            );
                    end

                end

            end

        join

        // Wait for transmitter to return to idle
        while (tx !== 1'b1)
            @(negedge clk);

        repeat (5) @(negedge clk);

        // Check for unexpected extra received bytes
        if (!dut.rx_fifo_empty) begin
            errors = errors + 1;
            $display("FAIL: Unexpected extra data in RX FIFO");
        end

        // Final results
        $display("----------------------------------------");
        $display("BURST TEST RESULTS");
        $display("----------------------------------------");

        $display("Bytes submitted : %0d", sent_count);
        $display("Bytes received  : %0d", received_count);
        $display("Errors          : %0d", errors);

        if (sent_count != 100) begin
            errors = errors + 1;
            $display("FAIL: Incorrect submitted byte count");
        end

        if (received_count != 100) begin
            errors = errors + 1;
            $display("FAIL: Incorrect received byte count");
        end

        if (errors == 0) begin
            $display("----------------------------------------");
            $display("ALL 100 BURST TESTS PASSED");
            $display("----------------------------------------");
        end
        else begin
            $display("----------------------------------------");
            $display("BURST TEST FAILED: %0d errors", errors);
            $display("----------------------------------------");
        end

        $finish;

    end

    initial begin
        #20000000;
        $fatal(1, "FAIL: Burst test timeout");
    end

endmodule
