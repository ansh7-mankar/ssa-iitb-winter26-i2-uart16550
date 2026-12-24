
 // SPDX-License-Identifier: Apache-2.0
module uart_fifo (
    input wire clk,
    input wire rst,

    input wire wr_en,
    input wire rd_en,

    input wire [7:0] din,
    output reg [7:0] dout,

    output wire full,
    output wire empty,
    output wire [4:0] count
);

    reg [7:0] mem [0:15];

    reg [3:0] wr_ptr;
    reg [3:0] rd_ptr;
    reg [4:0] fifo_count;

    assign count = fifo_count;
    assign full  = (fifo_count == 5'd16);
    assign empty = (fifo_count == 5'd0);

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr    <= 4'd0;
            rd_ptr    <= 4'd0;
            fifo_count <= 5'd0;
            dout      <= 8'd0;
        end else begin

            // Write operation
            if (wr_en && !full) begin
                mem[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1'b1;
            end

            // Read operation
            if (rd_en && !empty) begin
                dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end

            // Update FIFO occupancy
            case ({wr_en && !full, rd_en && !empty})
                2'b10: fifo_count <= fifo_count + 1'b1;
                2'b01: fifo_count <= fifo_count - 1'b1;
                default: fifo_count <= fifo_count;
            endcase

        end
    end

endmodule
