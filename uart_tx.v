module uart_tx #(
    parameter clk_freq = 50000000,
    parameter baud_rate = 9600
)
(
    input wire clk,
    input wire reset,
    input wire tx_start,
    input wire [7:0] data_in,

    output reg tx,
    output reg busy
);

    localparam clks_per_bit = clk_freq / baud_rate;

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [31:0] baud_counter;
    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    always @(posedge clk or posedge reset)
    begin
        if (reset)
        begin
            state        <= IDLE;
            tx           <= 1'b1;
            busy         <= 1'b0;
            baud_counter <= 0;
            shift_reg    <= 0;
            bit_count    <= 0;
        end

        else
        begin
            case (state)

                IDLE:
                begin
                    tx           <= 1'b1; 
                    busy         <= 1'b0;
                    baud_counter <= 0;

                    if (tx_start)
                    begin
                        shift_reg    <= data_in;
                        bit_count    <= 0;
                        baud_counter <= 0;
                        busy         <= 1'b1;
                        tx           <= 1'b0;
                        state        <= START;
                    end
                end

                START:
                begin
                    tx <= 1'b0;

                    if (baud_counter == clks_per_bit - 1)
                    begin
                        baud_counter <= 0;
                        tx           <= shift_reg[0];
                        state        <= DATA;
                    end
                    else
                    begin
                        baud_counter <= baud_counter + 1;
                    end
                end

                DATA:
                begin
                    if (baud_counter == clks_per_bit  - 1)
                    begin
                        baud_counter <= 0;

                        if (bit_count == 7)
                        begin
                            tx    <= 1'b1;
                            state <= STOP;
                        end
                        else
                        begin
                            bit_count <= bit_count + 1;
                            tx <= shift_reg[bit_count + 1'b1];
                        end
                    end
                    else
                    begin
                        baud_counter <= baud_counter + 1;
                    end
                end

                STOP:
                begin
                    tx <= 1'b1;

                    if (baud_counter == clks_per_bit - 1)
                    begin
                        baud_counter <= 0;
                        busy  <= 1'b0;
                        state <= IDLE;
                    end
                    else
                    begin
                        baud_counter <= baud_counter + 1;
                    end
                end

                default:
                begin
                    state        <= IDLE;
                    tx           <= 1'b1;
                    busy         <= 1'b0;
                    baud_counter <= 0;
                end

            endcase
        end
    end

endmodule
