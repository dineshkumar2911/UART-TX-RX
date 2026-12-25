
`timescale 1ns/1ps 

module uart_tx_tb;

    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] data_in;

    wire tx;
    wire busy;

    uart_tx #(
        .clk_freq(50000000),
        .baud_rate(9600)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy)
    );

   
    always #10 clk = ~clk;

    initial
    begin
        clk = 0;
        reset = 1;
        tx_start = 0;
        data_in = 0;

        #1000;
        reset = 0;

        #1000;
        data_in = 8'b10110010;
        tx_start = 1;

        #1000;
        tx_start = 0;

        #1200000;

        $finish;
    end

    initial
    begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);
    end

endmodule
