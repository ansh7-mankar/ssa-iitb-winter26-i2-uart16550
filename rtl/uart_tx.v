
// SPDX-License-Identifier: Apache-2.0
module uart_tx (
    input wire clk,
    input wire rst,
    input wire tick16x,
    input wire tx_start,
    input wire [7:0] tx_data,
    input wire parity_enable,
    input wire even_parity,
    output reg tx,
    output reg busy,
    output reg tx_done
);

    localparam IDLE   = 3'd0,
               START  = 3'd1,
               DATA   = 3'd2,
               PARITY = 3'd3,
               STOP   = 3'd4;

    reg [2:0] state;
    reg [7:0] shift_reg;
    reg [3:0] tick_count;
    reg [2:0] bit_count;
    reg parity_bit;

    always @(posedge clk) begin
        if (rst) begin
            state      <= IDLE;
            tx         <= 1'b1;
            busy       <= 1'b0;
            tx_done    <= 1'b0;
            shift_reg  <= 8'd0;
            tick_count <= 4'd0;
            bit_count  <= 3'd0;
            parity_bit <= 1'b0;
        end else begin
            tx_done <= 1'b0;

            case (state)

                IDLE: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;

                    if (tx_start) begin
                        shift_reg  <= tx_data;
                        // even_parity=1: even parity
                        // even_parity=0: odd parity
                        parity_bit <= (^tx_data) ^ (~even_parity);
                        tick_count <= 4'd0;
                        bit_count  <= 3'd0;
                        tx         <= 1'b0;
                        busy       <= 1'b1;
                        state      <= START;
                    end
                end

                START: begin
                    if (tick16x) begin
                        if (tick_count == 4'd15) begin
                            tick_count <= 4'd0;
                            tx         <= shift_reg[0];
                            state      <= DATA;
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                DATA: begin
                    if (tick16x) begin
                        if (tick_count == 4'd15) begin
                            tick_count <= 4'd0;

                            if (bit_count == 3'd7) begin
                                if (parity_enable) begin
                                    tx    <= parity_bit;
                                    state <= PARITY;
                                end else begin
                                    tx    <= 1'b1;
                                    state <= STOP;
                                end
                            end else begin
                                shift_reg <= {1'b0, shift_reg[7:1]};
                                bit_count <= bit_count + 1'b1;
                                tx        <= shift_reg[1];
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
                            tx         <= 1'b1;
                            state      <= STOP;
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    if (tick16x) begin
                        if (tick_count == 4'd15) begin
                            tick_count <= 4'd0;
                            tx         <= 1'b1;
                            busy       <= 1'b0;
                            tx_done    <= 1'b1;
                            state      <= IDLE;
                        end else begin
                            tick_count <= tick_count + 1'b1;
                        end
                    end
                end

                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                end

            endcase
        end
    end

endmodule
