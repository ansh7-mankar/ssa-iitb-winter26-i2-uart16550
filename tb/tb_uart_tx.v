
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

    initial begin
        $display("Starting UART TX test");

        repeat (3) @(posedge clk);
        rst = 0;

        repeat (2) @(posedge clk);
        tx_start = 1;
        @(posedge clk);
        tx_start = 0;

        wait(tx_done == 1);
        $display("TX completed. tx=%b busy=%b", tx, busy);

        repeat (5) @(posedge clk);

        if (busy == 0 && tx == 1)
            $display("PASS: TX completed and returned to idle.");
        else
            $display("FAIL: TX did not return to idle.");

        $finish;
    end

endmodule
