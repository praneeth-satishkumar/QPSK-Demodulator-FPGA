`timescale 1ns / 1ps

module uart_rx(
    input clk,
    input reset,
    input Rx,
    input baud_tick,
    output reg [7:0] rx_data,
    output reg data_ready,
    output reg baud_reset = 0
    );

    parameter IDLE = 2'b00, WAIT_HALF = 2'b01, RECEIVE = 2'b10, WRITE = 2'b11;
    
    reg [1:0] state = IDLE;
    reg [2:0] bit_count = 0;
    reg [7:0] in_data = 0;

    // Half-baud counter (for ~52,085 cycles at 100MHz)
    localparam HALF_BAUD_COUNT = 5208;  
    reg [15:0] half_baud_counter = 0;

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            data_ready <= 0;
            bit_count <= 0;
            in_data <= 0;
            rx_data <= 0;
            baud_reset <= 0;
            half_baud_counter <= 0;
        end else begin
            case (state)
                IDLE: begin
                    data_ready <= 0;
                    baud_reset <= 1;
                    if (Rx == 0) begin  // Start bit detected
                        baud_reset <= 0;
                        half_baud_counter <= 0;
                        state <= WAIT_HALF;
                    end
                end

                WAIT_HALF: begin
                    // Wait for half baud to center sampling
                    if (half_baud_counter < HALF_BAUD_COUNT) begin
                        half_baud_counter <= half_baud_counter + 1;
                    end else begin
                        bit_count <= 0;
                        state <= RECEIVE;
                    end
                end

                RECEIVE: begin
                    if (baud_tick) begin
                        in_data[bit_count] <= Rx;
                        bit_count <= bit_count + 1;
                        if (bit_count == 7)
                            state <= WRITE;
                    end
                end

                WRITE: begin
                    if (baud_tick) begin
                        rx_data <= in_data;
                        data_ready <= 1;
                        state <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
