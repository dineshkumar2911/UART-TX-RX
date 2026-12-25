
module uart_rx #(
    parameter clk_freq = 50000000,
    parameter baud_rate = 9600
)
(
    input wire clk,
    input wire reset,
    input wire rx,
    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg framing_error
);

    localparam clks_per_bit = clk_freq /  baud_rate;

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [31:0] baud_counter;
    reg [2:0] bit_count;
    reg [7:0] shift_reg;

    // ------------- Two-flop synchronizer  -------------//
    reg rx_sync1;
    reg rx_sync2;

    always @(posedge clk or posedge reset)
    begin
        if (reset)
        begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end
        else
        begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end 

    always @(posedge clk or posedge reset)
    begin
        if (reset)
        begin
            state         <= IDLE;
            baud_counter  <= 0;
            bit_count     <= 0;
            shift_reg     <= 0;
            rx_data       <= 0;
            rx_valid      <= 0;
            framing_error <= 0;
        end

        else
        begin
            rx_valid      <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                IDLE:
                begin
                    baud_counter <= 0;
                    bit_count <= 0;

                    if (rx_sync2 == 1'b0)
                    begin
                        state <= START;
                    end
                end
   
                START:
                begin
                    if (baud_counter == (clks_per_bit / 2) - 1)
                    begin
                        baud_counter <= 0;

                        if (rx_sync2 == 1'b0)
                        begin
                            bit_count <= 0;
                            state <= DATA;
                        end
                        else
                        begin
                            state <= IDLE;
                        end
                    end
                    else
                    begin
                        baud_counter <= baud_counter + 1;
                    end
                end

                DATA:
                begin
                    if (baud_counter == clks_per_bit - 1)
                    begin
                        baud_counter <= 0;

                        shift_reg[bit_count] <= rx_sync2;

                        if (bit_count == 7)
                        begin
                            state <= STOP;
                        end
                        else
                        begin
                            bit_count <= bit_count + 1;
                        end
                    end
                    else
                    begin
                        baud_counter <= baud_counter + 1;
                    end
                end
 
                STOP:
                begin
                    if (baud_counter == clks_per_bit - 1)
                    begin
                        baud_counter <= 0;
                        state <= IDLE;

                        if (rx_sync2 == 1'b1)
                        begin
                            rx_data <= shift_reg;
                            rx_valid <= 1'b1;
                        end
                        else
                        begin
                            framing_error <= 1'b1;
                        end
                    end
                    else
                    begin
                        baud_counter <= baud_counter + 1;
                    end
                end

                default:
                begin
                    state <= IDLE;
                    baud_counter <= 0;
                    bit_count <= 0;
                end

            endcase
        end
    end

endmodule
