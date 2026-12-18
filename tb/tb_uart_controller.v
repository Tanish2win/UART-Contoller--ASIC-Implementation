`timescale 1ns/1ps

module tb_uart_controller;
    // Small divider keeps simulation quick while preserving the UART protocol.
    localparam integer CLK_FREQ = 1000000;
    localparam integer BAUD_RATE = 100000;
    localparam integer BAUD_DIV = CLK_FREQ / BAUD_RATE;

    reg clk = 1'b0;
    reg rst = 1'b1;
    reg tx_start = 1'b0;
    reg [7:0] tx_data = 8'hA5;
    wire tx;
    wire tx_done;
    wire [7:0] rx_data;
    wire rx_done;

    uart_controller #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .rx(tx),
        .tx(tx),
        .tx_done(tx_done),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_controller.vcd");
        $dumpvars(0, tb_uart_controller);

        repeat (5) @(posedge clk);
        rst = 1'b0;
        repeat (3) @(posedge clk);

        @(negedge clk);
        tx_start = 1'b1;
        @(negedge clk);
        tx_start = 1'b0;

        wait (rx_done === 1'b1);
        #1;
        if (rx_data === tx_data) begin
            $display("PASS: transmitted 0x%02h, received 0x%02h",
                     tx_data, rx_data);
            $finish;
        end else begin
            $display("FAIL: transmitted 0x%02h, received 0x%02h",
                     tx_data, rx_data);
            $fatal(1);
        end
    end

    initial begin
        #20000;
        $display("FAIL: simulation timeout");
        $fatal(1);
    end
endmodule
