// 8-N-1 UART controller with independent TX and RX baud counters.
// Synthesizable Verilog-2001. Active-high asynchronous reset.
module uart_controller #(
    parameter integer CLK_FREQ  = 50000000,
    parameter integer BAUD_RATE = 9600
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    input  wire       rx,

    output reg        tx,
    output reg        tx_done,
    output reg [7:0]  rx_data,
    output reg        rx_done
);

    localparam integer BAUD_DIV_RAW = CLK_FREQ / BAUD_RATE;
    localparam integer BAUD_DIV = (BAUD_DIV_RAW < 2) ? 2 : BAUD_DIV_RAW;
    localparam integer COUNT_W = (BAUD_DIV <= 2) ? 1 : $clog2(BAUD_DIV);

    localparam [1:0] TX_IDLE  = 2'd0,
                     TX_START = 2'd1,
                     TX_DATA  = 2'd2,
                     TX_STOP  = 2'd3;

    localparam [1:0] RX_IDLE  = 2'd0,
                     RX_START = 2'd1,
                     RX_DATA  = 2'd2,
                     RX_STOP  = 2'd3;

    reg [1:0] tx_state, rx_state;
    reg [COUNT_W-1:0] tx_count, rx_count;
    reg [2:0] tx_bit_index, rx_bit_index;
    reg [7:0] tx_shift, rx_shift;

    reg rx_meta, rx_sync;

    // Synchronize asynchronous serial input to the local clock.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // Transmitter: start bit, eight LSB-first data bits, stop bit.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_state     <= TX_IDLE;
            tx_count     <= {COUNT_W{1'b0}};
            tx_bit_index <= 3'd0;
            tx_shift     <= 8'd0;
            tx           <= 1'b1;
            tx_done      <= 1'b0;
        end else begin
            tx_done <= 1'b0;
            case (tx_state)
                TX_IDLE: begin
                    tx <= 1'b1;
                    tx_count <= {COUNT_W{1'b0}};
                    if (tx_start) begin
                        tx_shift <= tx_data;
                        tx <= 1'b0;
                        tx_count <= BAUD_DIV - 1;
                        tx_bit_index <= 3'd0;
                        tx_state <= TX_START;
                    end
                end

                TX_START: begin
                    if (tx_count == 0) begin
                        tx <= tx_shift[0];
                        tx_shift <= {1'b0, tx_shift[7:1]};
                        tx_count <= BAUD_DIV - 1;
                        tx_bit_index <= 3'd1;
                        tx_state <= TX_DATA;
                    end else begin
                        tx_count <= tx_count - 1'b1;
                    end
                end

                TX_DATA: begin
                    if (tx_count == 0) begin
                        tx_count <= BAUD_DIV - 1;
                        if (tx_bit_index == 3'd7) begin
                            tx <= 1'b1;
                            tx_state <= TX_STOP;
                        end else begin
                            tx <= tx_shift[0];
                            tx_shift <= {1'b0, tx_shift[7:1]};
                            tx_bit_index <= tx_bit_index + 1'b1;
                        end
                    end else begin
                        tx_count <= tx_count - 1'b1;
                    end
                end

                TX_STOP: begin
                    if (tx_count == 0) begin
                        tx <= 1'b1;
                        tx_done <= 1'b1;
                        tx_count <= {COUNT_W{1'b0}};
                        tx_state <= TX_IDLE;
                    end else begin
                        tx_count <= tx_count - 1'b1;
                    end
                end

                default: begin
                    tx_state <= TX_IDLE;
                    tx <= 1'b1;
                end
            endcase
        end
    end

    // Receiver samples start-bit center, then each data-bit center,
    // and finally validates the stop bit.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_state     <= RX_IDLE;
            rx_count     <= {COUNT_W{1'b0}};
            rx_bit_index <= 3'd0;
            rx_shift     <= 8'd0;
            rx_data      <= 8'd0;
            rx_done      <= 1'b0;
        end else begin
            rx_done <= 1'b0;
            case (rx_state)
                RX_IDLE: begin
                    rx_count <= {COUNT_W{1'b0}};
                    rx_bit_index <= 3'd0;
                    if (rx_sync == 1'b0) begin
                        rx_count <= (BAUD_DIV / 2) - 1;
                        rx_state <= RX_START;
                    end
                end

                RX_START: begin
                    if (rx_count == 0) begin
                        if (rx_sync == 1'b0) begin
                            rx_count <= BAUD_DIV - 1;
                            rx_bit_index <= 3'd0;
                            rx_state <= RX_DATA;
                        end else begin
                            rx_state <= RX_IDLE;
                        end
                    end else begin
                        rx_count <= rx_count - 1'b1;
                    end
                end

                RX_DATA: begin
                    if (rx_count == 0) begin
                        rx_shift[rx_bit_index] <= rx_sync;
                        rx_count <= BAUD_DIV - 1;
                        if (rx_bit_index == 3'd7) begin
                            rx_state <= RX_STOP;
                        end else begin
                            rx_bit_index <= rx_bit_index + 1'b1;
                        end
                    end else begin
                        rx_count <= rx_count - 1'b1;
                    end
                end

                RX_STOP: begin
                    if (rx_count == 0) begin
                        if (rx_sync == 1'b1) begin
                            rx_data <= rx_shift;
                            rx_done <= 1'b1;
                        end
                        rx_count <= {COUNT_W{1'b0}};
                        rx_state <= RX_IDLE;
                    end else begin
                        rx_count <= rx_count - 1'b1;
                    end
                end

                default: begin
                    rx_state <= RX_IDLE;
                    rx_count <= {COUNT_W{1'b0}};
                end
            endcase
        end
    end

endmodule
