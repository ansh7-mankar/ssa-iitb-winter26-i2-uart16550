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

    reg received = 0;
    reg [7:0] captured_data = 0;

    integer count = 0;
    integer i;

    reg [7:0] test_data = 8'hA5;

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

    // Generate one tick16x pulse every 16 clock cycles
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

    // Capture the receiver's one-cycle valid pulse
    always @(posedge clk) begin
        if (rst) begin
            received <= 0;
            captured_data <= 0;
        end else if (rx_valid) begin
            received <= 1;
            captured_data <= rx_data;
        end
    end

    // Send one UART bit for 16 oversampling ticks
    task send_bit;
        input bit_value;
        integer j;
        begin
            rx = bit_value;
            for (j = 0; j < 16; j = j + 1)
                @(posedge tick16x);
        end
    endtask

    initial begin
        $display("Starting UART RX test");

        repeat (3) @(posedge clk);
        rst = 0;

        repeat (3) @(posedge tick16x);

        // Start bit
        send_bit(1'b0);

        // Eight data bits, least significant bit first
        for (i = 0; i < 8; i = i + 1)
            send_bit(test_data[i]);

        // Stop bit
        send_bit(1'b1);

        // Allow receiver to finish processing
        repeat (5) @(posedge clk);

        if (received &&
            captured_data == test_data &&
            !parity_error &&
            !framing_error) begin

            $display("PASS: Received %h correctly", captured_data);

        end else begin

            $display("FAIL: received=%b data=%h parity=%b framing=%b",
                     received, captured_data,
                     parity_error, framing_error);

        end

        $finish;
    end

    // Prevent an indefinitely running simulation
    initial begin
        #100000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule

