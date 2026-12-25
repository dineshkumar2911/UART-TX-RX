

`timescale 1ns/1ps

module uart_rx_tb;
    reg clk;
    reg reset;
    reg rx;

    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    // -------------  Expected received data --------------//

    reg [7:0] expected_data;
    integer received_count;
    integer i;

    initial
    begin
        clk = 0;
        forever #10 clk = ~clk;
    end

 uart_rx #(
        .clk_freq(50000000),
        .baud_rate(9600)
    ) DUT (
        .clk(clk),
        .reset(reset),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    task send_bit;

        input bit_value;

        integer j;

        begin
            @(negedge clk);
            rx = bit_value;

            for (j = 0; j < 10; j = j + 1)
                @(negedge clk);
        end

    endtask

    task send_byte;
        input [7:0] data;
        integer k;
        begin
            send_bit(1'b0);
            for (k = 0; k < 8; k = k + 1)
            begin
                send_bit(data[k]);
            end
            send_bit(1'b1);
        end
    endtask


    always @(posedge clk)
    begin
        if (rx_valid)
        begin

            $display("Received Data = %b", rx_data);

            if (rx_data !== expected_data)
            begin
                $display("FAIL: Incorrect received data");
                $fatal;
            end

            else
            begin
                $display("PASS: Correct data received");
                received_count = received_count + 1;
            end

        end

        if (framing_error)
        begin
            $display("FAIL: Framing Error");
            $fatal;
        end

    end

    initial
    begin

        $dumpfile("uart_rx.vcd");
        $dumpvars(0, uart_rx_tb);

        // Initial values

        clk = 0;
        reset = 1;
        rx = 1;

        expected_data = 8'b10110010;
        received_count = 0;

        // ------------  Wait during reset  ------------//

        repeat (5) @(posedge clk);

        @(negedge clk);
        reset = 0;

        //-----------   Wait before transmission  --------//

        repeat (3) @(posedge clk);

        // ----------   Send UART byte  -------------//

        $display("Starting UART RX Test");

        send_byte(expected_data);

        // ----------  Wait for receiver completion  ----------//

        repeat (10) @(posedge clk);

        // ----------   Final verification   ---------------//

        if (received_count == 1)
        begin
            $display("UART RX TEST PASSED");
        end

        else
        begin
            $display("UART RX TEST FAILED");
            $fatal;
        end

        $finish;

    end

endmodule
