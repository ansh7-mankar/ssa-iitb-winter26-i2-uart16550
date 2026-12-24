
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

    integer valid_count = 0;
    reg [7:0] captured_data = 0;

    integer i;
    integer j;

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
            j <= 0;
            tick16x <= 0;
        end else if (j == 15) begin
            j <= 0;
            tick16x <= 1;
        end else begin
            j <= j + 1;
            tick16x <= 0;
        end
    end

    // Count and capture every receive event
    always @(posedge clk) begin
        if (rst) begin
            valid_count <= 0;
            captured_data <= 0;
        end else if (rx_valid) begin
            valid_count <= valid_count + 1;
            captured_data <= rx_data;
        end
    end

    task send_bit;
        input bit_value;
        integer k;
        begin
            rx = bit_value;
            repeat (16) @(posedge tick16x);
        end
    endtask

    initial begin
        $display("Starting UART RX self-checking test");

        repeat (3) @(posedge clk);
        rst = 0;

        repeat (3) @(posedge tick16x);

        send_bit(1'b0);

        for (i = 0; i < 8; i = i + 1)
            send_bit(test_data[i]);

        send_bit(1'b1);

        repeat (5) @(posedge clk);

        if (valid_count != 1)
            $fatal(1, "FAIL: Expected 1 receive event, got %0d",
                   valid_count);

        if (captured_data !== test_data)
            $fatal(1, "FAIL: Expected %h, received %h",
                   test_data, captured_data);

        if (parity_error !== 1'b0)
            $fatal(1, "FAIL: Unexpected parity error");

        if (framing_error !== 1'b0)
            $fatal(1, "FAIL: Unexpected framing error");

        $display("PASS: UART RX received %h correctly", captured_data);
        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
