
 // SPDX-License-Identifier: Apache-2.0
module uart_rx (
    input wire clk,
    input wire rst,
    input wire tick16x,
    input wire rx,
    input wire parity_enable,
    input wire even_parity,

    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg parity_error,
    output reg framing_error
);

    localparam IDLE   = 3'd0,
               START  = 3'd1,
               DATA   = 3'd2,
               PARITY = 3'd3,
               STOP   = 3'd4;

    reg [2:0] state;
    reg [3:0] tick_count;
    reg [2:0] bit_count;
    reg [7:0] shift_reg;

    always @(posedge clk) begin
        if (rst) begin
            state         <= IDLE;
            tick_count    <= 4'd0;
            bit_count     <= 3'd0;
            shift_reg     <= 8'd0;
            rx_data       <= 8'd0;
            rx_valid      <= 1'b0;
            parity_error  <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            rx_valid <= 1'b0;

            case (state)

                IDLE: begin
                    tick_count <= 4'd0;
                    bit_count  <= 3'd0;

                    if (tick16x && !rx) begin
                        state <= START;
                    end
                end

                START: begin
                    if (tick16x) begin
                        if (tick_count == 4'd7) begin
                            tick_count <= 4'd0;

                            if (!rx)
                                state <= DATA;
                            else
                                state <= IDLE;
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                DATA: begin
                    if (tick16x) begin
                        if (tick_count == 4'd15) begin
                            tick_count <= 4'd0;
                            shift_reg[bit_count] <= rx;

                            if (bit_count == 3'd7) begin
                                bit_count <= 3'd0;

                                if (parity_enable)
                                    state <= PARITY;
                                else
                                    state <= STOP;
                            end else begin
                                bit_count <= bit_count + 1'b1;
                            end
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                PARITY: begin
                    if (tick16x) begin
                        if (tick_count == 4'd15) begin
                            tick_count <= 4'd0;
                            parity_error <=
                                (rx != ((^shift_reg) ^ (~even_parity)));
                            state <= STOP;
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    if (tick16x) begin
                        if (tick_count == 4'd15) begin
                            tick_count <= 4'd0;
                            framing_error <= !rx;
                            rx_data <= shift_reg;
                            rx_valid <= rx;
                            state <= IDLE;
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
