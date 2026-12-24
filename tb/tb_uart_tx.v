
`timescale 1ns/1ps

module tb_uart_tx;

    reg clk = 0;
    reg rst = 1;
    reg tick16x = 0;
    reg tx_start = 0;
    reg [7:0] tx_data = 8'hA5;
    reg parity_enable = 0;
    reg even_parity = 1;

    wire tx;
    wire busy;
    wire tx_done;

    integer count = 0;
    integer i;
    integer done_count = 0;

    reg [7:0] captured_data = 0;

    uart_tx dut (
        .clk(clk),
        .rst(rst),
        .tick16x(tick16x),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .parity_enable(parity_enable),
        .even_parity(even_parity),
        .tx(tx),
        .busy(busy),
        .tx_done(tx_done)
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

    // Count transmission completion pulses
    always @(posedge clk) begin
        if (rst)
            done_count <= 0;
        else if (tx_done)
            done_count <= done_count + 1;
    end

    initial begin
        $display("Starting UART TX self-checking test");

        repeat (3) @(negedge clk);
        rst = 0;

        // Start transmission
        wait(tick16x == 1);
        @(negedge clk);
        tx_start = 1;
        @(negedge clk);
        tx_start = 0;

        // Check start bit at its midpoint
        repeat (8) @(posedge tick16x);
        #1;
        if (tx !== 1'b0)
            $fatal(1, "FAIL: Invalid start bit");

        // Sample eight data bits at their midpoints
        for (i = 0; i < 8; i = i + 1) begin
            repeat (16) @(posedge tick16x);
            #1;
            captured_data[i] = tx;
        end

        if (captured_data !== tx_data)
            $fatal(1, "FAIL: Expected data %h, received %h",
                   tx_data, captured_data);

        // Check stop bit
        repeat (16) @(posedge tick16x);
        #1;
        if (tx !== 1'b1)
            $fatal(1, "FAIL: Invalid stop bit");

        wait(tx_done == 1);
        @(negedge clk);

        if (busy !== 1'b0)
            $fatal(1, "FAIL: TX still busy after completion");

        if (tx !== 1'b1)
            $fatal(1, "FAIL: TX did not return to idle");

        if (done_count != 1)
            $fatal(1, "FAIL: Expected one tx_done pulse, got %0d",
                   done_count);

        $display("PASS: UART TX transmitted %h correctly", captured_data);
        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
