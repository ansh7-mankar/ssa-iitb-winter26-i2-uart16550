
`timescale 1ns/1ps

module tb_uart_rx;

    reg clk = 0;
    reg rst = 1;
    reg tick16x = 0;
    reg rx = 1;
    reg parity_enable = 0;
    reg even_parity = 1;

    wire [7:0] rx_data;
    wire rx_valid;
    wire parity_error;
    wire framing_error;

    uart_rx dut (
        .clk(clk),
        .rst(rst),
        .tick16x(tick16x),
        .rx(rx),
        .parity_enable(parity_enable),
        .even_parity(even_parity),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .parity_error(parity_error),
        .framing_error(framing_error)
    );

    always #5 clk = ~clk;

    // One tick16x pulse every 16 clock cycles
    integer count = 0;

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
            tick16x <= 0;
        end else if (count == 15) begin
            count <= 0;
            tick16x <= 1;
        end else begin
            count <= count + 1;
            tick16x <= 0;
        end
    end

    // Hold each serial bit for 16 tick16x pulses
    task send_bit;
        input bit_value;
        integer i;
        begin
            rx = bit_value;
            for (i = 0; i < 16; i = i + 1)
                @(posedge tick16x);
        end
    endtask

    integer i;
    reg [7:0] test_data;

    initial begin
        test_data = 8'hA5;

        $display("Starting UART RX test");

        repeat (3) @(posedge clk);
        rst = 0;

        repeat (3) @(posedge tick16x);

        // Start bit
        send_bit(1'b0);

        // Eight data bits, LSB first
        for (i = 0; i < 8; i = i + 1)
            send_bit(test_data[i]);

        // Stop bit
        send_bit(1'b1);

        repeat (5) @(posedge clk);

        if (rx_data == test_data && rx_valid &&
            !parity_error && !framing_error)
            $display("PASS: Received %h correctly", rx_data);
        else
            $display("FAIL: rx_data=%h valid=%b parity=%b framing=%b",
                     rx_data, rx_valid, parity_error, framing_error);

        $finish;
    end

endmodule
