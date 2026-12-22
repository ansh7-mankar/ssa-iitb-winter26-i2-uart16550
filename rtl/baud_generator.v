// SPDX-License-Identifier: Apache-2.0
module baud_generator (
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] divisor,
    output reg         tick16x
);

    reg [15:0] counter;

    always @(posedge clk) begin
        if (rst) begin
            counter <= 16'd0;
            tick16x <= 1'b0;
        end
        else if (divisor == 16'd0) begin
            counter <= 16'd0;
            tick16x <= 1'b0;
        end
        else if (counter >= divisor - 16'd1) begin
            counter <= 16'd0;
            tick16x <= 1'b1;
        end
        else begin
            counter <= counter + 16'd1;
            tick16x <= 1'b0;
        end
    end

endmodule
