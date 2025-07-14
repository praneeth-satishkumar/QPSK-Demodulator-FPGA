`timescale 1ns / 1ps

module top(
    input clk,
    input Rx,
    input pb,
    output wire [15:0] led
    );
    
    wire baud_tick;
    wire [7:0] rx_data;
    wire data_ready;
    wire reset;
    wire [1:0] bit_out;
    wire bit_valid;
    wire baud_reset_rx;
    
    reset_button r(clk, pb, reset);
    uart_rx u(clk, reset, Rx, baud_tick, rx_data, data_ready, baud_reset_rx);
    baudrate_gen b(clk, reset, baud_reset_rx, baud_tick);
    qpsk_demodulator demmod(clk, reset, data_ready, rx_data, bit_out, bit_valid
);
    led_output out(clk, reset, bit_out, bit_valid, led);
//    assign led = bit_out;
    
endmodule
