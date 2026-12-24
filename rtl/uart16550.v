
 // SPDX-License-Identifier: Apache-2.0
module uart16550 (
    input wire clk,
    input wire rst,

    // Processor register bus
    input wire [2:0] addr,
    input wire [7:0] wdata,
    output wire [7:0] rdata,
    input wire wr_stb,
    input wire rd_stb,

    // Serial interface
    input wire rx,
    output wire tx,

    // Interrupt
    output wire interrupt
);

    // --------------------------------------------------
    // Internal configuration signals
    // --------------------------------------------------

    wire [15:0] divisor;
    wire [7:0] lcr;
    wire [7:0] mcr;

    wire parity_enable;
    wire even_parity;

    assign parity_enable = lcr[3];
    assign even_parity   = lcr[4];

    // --------------------------------------------------
    // Baud generator
    // --------------------------------------------------

    wire tick16x;

    baud_generator baud_inst (
        .clk(clk),
        .rst(rst),
        .divisor(divisor),
        .tick16x(tick16x)
    );

    // --------------------------------------------------
    // TX FIFO
    // --------------------------------------------------

    wire [7:0] tx_fifo_din;
    wire tx_fifo_wr_en;
    wire tx_fifo_full;
    wire tx_fifo_empty;
    wire [4:0] tx_fifo_count;

    wire [7:0] tx_fifo_dout;

    reg tx_fifo_rd_en;

    wire tx_fifo_reset;
    wire rx_fifo_reset;

    uart_fifo tx_fifo (
        .clk(clk),
        .rst(rst | tx_fifo_reset),
        .wr_en(tx_fifo_wr_en),
        .rd_en(tx_fifo_rd_en),
        .din(tx_fifo_din),
        .dout(tx_fifo_dout),
        .full(tx_fifo_full),
        .empty(tx_fifo_empty),
        .count(tx_fifo_count)
    );

    // --------------------------------------------------
    // UART transmitter
    // --------------------------------------------------

    reg tx_start;
    wire tx_internal;
    wire tx_busy;
    wire tx_done;

    uart_tx tx_inst (
        .clk(clk),
        .rst(rst),
        .tick16x(tick16x),
        .tx_start(tx_start),
        .tx_data(tx_fifo_dout),
        .parity_enable(parity_enable),
        .even_parity(even_parity),
        .tx(tx_internal),
        .busy(tx_busy),
        .tx_done(tx_done)
    );

    // --------------------------------------------------
    // TX FIFO read controller
    // --------------------------------------------------

    localparam TX_IDLE = 2'd0;
    localparam TX_LOAD = 2'd1;
    localparam TX_WAIT = 2'd2;

    reg [1:0] tx_state;

    always @(posedge clk) begin

        if (rst) begin
            tx_state     <= TX_IDLE;
            tx_fifo_rd_en <= 1'b0;
            tx_start      <= 1'b0;
        end else begin

            tx_fifo_rd_en <= 1'b0;
            tx_start      <= 1'b0;

            case (tx_state)

                TX_IDLE: begin
                    if (!tx_fifo_empty && !tx_busy) begin
                        tx_fifo_rd_en <= 1'b1;
                        tx_state <= TX_LOAD;
                    end
                end

                TX_LOAD: begin
                    // FIFO output has updated after the read.
                    tx_start <= 1'b1;
                    tx_state <= TX_WAIT;
                end

                TX_WAIT: begin
                    if (tx_done)
                        tx_state <= TX_IDLE;
                end

                default: begin
                    tx_state <= TX_IDLE;
                end

            endcase
        end
    end

    // --------------------------------------------------
    // Loopback and serial output
    // --------------------------------------------------

    wire rx_internal;

    assign rx_internal = mcr[4] ? tx_internal : rx;

    // External TX stays idle-high in loopback mode.
    assign tx = mcr[4] ? 1'b1 : tx_internal;

    // --------------------------------------------------
    // UART receiver
    // --------------------------------------------------

    wire [7:0] rx_data;
    wire rx_valid;
    wire parity_error;
    wire framing_error;

    uart_rx rx_inst (
        .clk(clk),
        .rst(rst),
        .tick16x(tick16x),
        .rx(rx_internal),
        .parity_enable(parity_enable),
        .even_parity(even_parity),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .parity_error(parity_error),
        .framing_error(framing_error)
    );

    // --------------------------------------------------
    // RX FIFO
    // --------------------------------------------------

    wire [7:0] rx_fifo_dout;
    wire rx_fifo_full;
    wire rx_fifo_empty;
    wire [4:0] rx_fifo_count;

    wire rx_fifo_rd_en;

    reg rx_overrun_error;

    wire rx_fifo_wr_en;

    assign rx_fifo_wr_en = rx_valid && !rx_fifo_full;

    uart_fifo rx_fifo (
        .clk(clk),
        .rst(rst | rx_fifo_reset),
        .wr_en(rx_fifo_wr_en),
        .rd_en(rx_fifo_rd_en),
        .din(rx_data),
        .dout(rx_fifo_dout),
        .full(rx_fifo_full),
        .empty(rx_fifo_empty),
        .count(rx_fifo_count)
    );

    // Record receive overrun.
    always @(posedge clk) begin
        if (rst)
            rx_overrun_error <= 1'b0;
        else if (rx_valid && rx_fifo_full)
            rx_overrun_error <= 1'b1;
    end

    // --------------------------------------------------
    // Register block
    // --------------------------------------------------

    uart_registers registers_inst (

        .clk(clk),
        .rst(rst),

        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .wr_stb(wr_stb),
        .rd_stb(rd_stb),
        .interrupt(interrupt),

        .tx_fifo_din(tx_fifo_din),
        .tx_fifo_wr_en(tx_fifo_wr_en),
        .tx_fifo_full(tx_fifo_full),
        .tx_fifo_empty(tx_fifo_empty),
        .tx_busy(tx_busy),

        .rx_fifo_dout(rx_fifo_dout),
        .rx_fifo_empty(rx_fifo_empty),
        .rx_fifo_count(rx_fifo_count),
        .rx_fifo_rd_en(rx_fifo_rd_en),

        .tx_fifo_reset(tx_fifo_reset),
        .rx_fifo_reset(rx_fifo_reset),

        .divisor(divisor),
        .lcr_out(lcr),
        .mcr_out(mcr),

        .rx_parity_error(parity_error),
        .rx_framing_error(framing_error),
        .rx_break_error(1'b0),
        .rx_overrun_error(rx_overrun_error)
    );

endmodule
