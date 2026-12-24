`timescale 1ns / 1ps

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
            // Wait until TX FIFO has space.
            while (dut.tx_fifo_full)
                @(negedge clk);

            write_reg(3'd0, d);
            sent_count = sent_count + 1;
        end
    endtask

    task read_byte;
    output [7:0] d;
    begin
        // Wait for received data.
        while (dut.rx_fifo_empty)
            @(negedge clk);

        // Request an RBR read.
        @(negedge clk);
        addr = 3'd0;
        rd_stb = 1;

        // First clock: register block asserts rx_fifo_rd_en.
        // Second clock: RX FIFO updates its registered dout.
        repeat (2) @(negedge clk);

        // Now the FIFO output contains the byte just removed.
        d = rdata;

        rd_stb = 0;

        @(negedge clk);
    end
endtask

    initial begin

        $display("--------------------------------");
        $display("UART 100-BYTE BURST TEST");
        $display("--------------------------------");

        repeat (5) @(negedge clk);
        rst = 0;

        // Enable DLAB.
        write_reg(3, 8'h80);

        // Divisor = 4.
        write_reg(0, 8'h04);
        write_reg(1, 8'h00);

        // 8 data bits, no parity, one stop bit.
        write_reg(3, 8'h03);

        // Enable FIFO.
        write_reg(2, 8'h01);

        // Enable internal loopback.
        write_reg(4, 8'h10);

        $display("UART configured");

        fork

            begin : TRANSMITTER
                for (tx_i = 0; tx_i < 100; tx_i = tx_i + 1) begin
                    send_byte(tx_i[7:0]);
                end

                $display("Transmitter submitted %0d bytes", sent_count);
            end

            begin : RECEIVER
                for (rx_i = 0; rx_i < 100; rx_i = rx_i + 1) begin

                    read_byte(received_byte);

                    if (received_byte !== rx_i[7:0]) begin
                        errors = errors + 1;

                        $display(
                            "FAIL index=%0d expected=%02h received=%02h",
                            rx_i, rx_i[7:0], received_byte
                        );
                    end
                    else begin
                        received_count = received_count + 1;

                        if ((rx_i % 10) == 0)
                            $display("Received byte %0d correctly", rx_i);
                    end

                end
            end

        join

        $display("--------------------------------");
        $display("Bytes submitted : %0d", sent_count);
        $display("Bytes received  : %0d", received_count);
        $display("Errors          : %0d", errors);
        $display("--------------------------------");

        if (sent_count == 100 &&
            received_count == 100 &&
            errors == 0)
            $display("ALL 100 BURST TESTS PASSED");
        else
            $display("BURST TEST FAILED");

        $finish;
    end

    initial begin
        #200000000;
        $display("TIMEOUT: Test did not finish");
        $finish;
    end

endmodule
