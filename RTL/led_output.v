`timescale 1ns / 1ps

module led_output(
    input clk,
    input reset,
    input [1:0] bit_out,
    input bit_valid,
    output reg [15:0] led
    );
    
    integer index = 0;
    
    always@ (posedge clk) begin
    
        if (reset) begin
            index <= 0;
            led <= 0;
        end else begin
            if (bit_valid) begin
                led[index] <= bit_out[0];
                led[index + 1] <= bit_out[1];
                index = index + 2;
                if (index >= 14) index = 0;
            end
        end
    end
    
endmodule
