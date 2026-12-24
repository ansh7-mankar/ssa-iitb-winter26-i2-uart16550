
 // SPDX-License-Identifier: Apache-2.0
module uart_registers (
    input wire clk,
    input wire rst,

    // Register bus
    input wire [2:0] addr,
    input wire [7:0] wdata,
    output reg [7:0] rdata,
    input wire wr_stb,
    input wire rd_stb,
    output wire interrupt,

    // TX FIFO interface
    output reg [7:0] tx_fifo_din,
    output reg tx_fifo_wr_en,
    input wire tx_fifo_full,
    input wire tx_fifo_empty,
    input wire tx_busy,

    // RX FIFO interface
    input wire [7:0] rx_fifo_dout,
    input wire rx_fifo_empty,
    input wire [4:0] rx_fifo_count,
    output reg rx_fifo_rd_en,

    // FIFO reset controls
    output reg tx_fifo_reset,
    output reg rx_fifo_reset,

    // UART configuration
    output wire [15:0] divisor,
    output wire [7:0] lcr_out,
    output wire [7:0] mcr_out,

    // Receiver error inputs
    input wire rx_parity_error,
    input wire rx_framing_error,
    input wire rx_break_error,
    input wire rx_overrun_error
);

    reg [7:0] ier;
    reg [7:0] iir;
    reg [7:0] fcr;
    reg [7:0] lcr;
    reg [7:0] mcr;
    reg [7:0] dll;
    reg [7:0] dlm;
    reg [7:0] scr;

    wire dlab;
    wire rls_pending;
    wire rda_pending;
    wire thre_pending;

    wire [4:0] rx_trigger_level;

    assign dlab = lcr[7];

    assign divisor = {dlm, dll};
    assign lcr_out = lcr;
    assign mcr_out = mcr;

    // Receive FIFO trigger level
    assign rx_trigger_level =
        (fcr[7:6] == 2'b00) ? 5'd1  :
        (fcr[7:6] == 2'b01) ? 5'd4  :
        (fcr[7:6] == 2'b10) ? 5'd8  :
                              5'd14;

    // Interrupt conditions
    assign rls_pending =
        rx_overrun_error |
        rx_parity_error |
        rx_framing_error |
        rx_break_error;

    assign rda_pending = !rx_fifo_empty &&
                         (rx_fifo_count >= rx_trigger_level);

    assign thre_pending = tx_fifo_empty && !tx_busy;

    // Interrupt priority:
    // RLS > RDA > THRE
    assign interrupt =
        (ier[2] && rls_pending) ||
        (ier[0] && rda_pending) ||
        (ier[1] && thre_pending);

    // IIR encoding:
    // 011 = Receiver Line Status
    // 010 = Received Data Available
    // 001 = Transmitter Holding Register Empty
    // 111 = No interrupt pending
    always @(*) begin
        if (ier[2] && rls_pending)
            iir = 8'h06;
        else if (ier[0] && rda_pending)
            iir = 8'h04;
        else if (ier[1] && thre_pending)
            iir = 8'h02;
        else
            iir = 8'h01;

        if (fcr[0])
            iir[7:6] = 2'b11;
        else
            iir[7:6] = 2'b00;
    end

    // Combinational register read
    always @(*) begin
        rdata = 8'h00;

        case (addr)

            3'd0: begin
                if (dlab)
                    rdata = dll;
                else
                    rdata = rx_fifo_dout;
            end

            3'd1: begin
                if (dlab)
                    rdata = dlm;
                else
                    rdata = ier;
            end

            3'd2: rdata = iir;

            3'd3: rdata = lcr;

            3'd4: rdata = mcr;

            3'd5: begin
                rdata[0] = !rx_fifo_empty;
                rdata[1] = rx_overrun_error;
                rdata[2] = rx_parity_error;
                rdata[3] = rx_framing_error;
                rdata[4] = rx_break_error;
                rdata[5] = tx_fifo_empty;
                rdata[6] = tx_fifo_empty && !tx_busy;
                rdata[7] = 1'b0;
            end

            3'd6: begin
                // Loopback modem-status readback
                if (mcr[4])
                    rdata = {mcr[3:0], 4'b0000};
                else
                    rdata = 8'h00;
            end

            3'd7: rdata = scr;

            default: rdata = 8'h00;

        endcase
    end

    // Synchronous register writes and read side effects
    always @(posedge clk) begin
        if (rst) begin
            ier <= 8'h00;
            fcr <= 8'h00;
            lcr <= 8'h00;
            mcr <= 8'h00;
            dll <= 8'h00;
            dlm <= 8'h00;
            scr <= 8'h00;

            tx_fifo_din <= 8'h00;
            tx_fifo_wr_en <= 1'b0;
            rx_fifo_rd_en <= 1'b0;

            tx_fifo_reset <= 1'b0;
            rx_fifo_reset <= 1'b0;

        end else begin

            // Default: all control pulses are inactive
            tx_fifo_wr_en <= 1'b0;
            rx_fifo_rd_en <= 1'b0;
            tx_fifo_reset <= 1'b0;
            rx_fifo_reset <= 1'b0;

            if (wr_stb && !rd_stb) begin

                case (addr)

                    3'd0: begin
                        if (dlab) begin
                            dll <= wdata;
                        end else if (!tx_fifo_full) begin
                            tx_fifo_din <= wdata;
                            tx_fifo_wr_en <= 1'b1;
                        end
                    end

                    3'd1: begin
                        if (dlab)
                            dlm <= wdata;
                        else
                            ier <= {5'b00000, wdata[2:0]};
                    end

                    3'd2: begin
                        fcr <= {wdata[7:3], 3'b000};

                        if (wdata[1])
                            rx_fifo_reset <= 1'b1;

                        if (wdata[2])
                            tx_fifo_reset <= 1'b1;
                    end

                    3'd3: lcr <= wdata;

                    3'd4: mcr <= wdata;

                    3'd7: scr <= wdata;

                    default: begin
                    end

                endcase

            end

            // Reading RBR pops the receive FIFO
            if (rd_stb && !wr_stb && addr == 3'd0 && !dlab) begin
                if (!rx_fifo_empty)
                    rx_fifo_rd_en <= 1'b1;
            end

        end
    end

endmodule
