`timescale 1ns / 1ps

module top_tb;

    reg clk;
    reg Rx;
    reg pb;
    wire [15:0] led;
    
    top uut(clk, Rx, pb, led);
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns period
        Rx = 1;
        pb = 1;
    end
    
    task send_uart_byte;
        input [7:0] byte;
        integer i;
        begin
            Rx = 0;               // Start bit
            #(52085);             // Wait half baud before 1st data bit
            for (i = 0; i < 8; i = i + 1) begin
                Rx = byte[i];
                #(104170);        // Full baud for each data bit
            end
            Rx = 1;               // Stop bit
            #(104170);            // Stop bit duration
        end
    endtask
    
    initial begin
        pb = 1;
        Rx = 1; // UART idle

        // Reset sequence
        #100;
        pb = 0; #100; pb = 1; #100; pb = 0;
        
        #10000;
        $stop;

        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111); // 127 -> 8'h7f
        send_uart_byte(8'b10000001); // 129 -> 8'h81
        send_uart_byte(8'b11111111); // 255 -> 8'hff
        send_uart_byte(8'b10000000); // 128 -> 8'h80
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b01111111);
        send_uart_byte(8'b11111111);
        send_uart_byte(8'b10000001);
        send_uart_byte(8'b10000000);
        send_uart_byte(8'b11111111);
        $stop;
        
        // Done
        #471175;
    end

endmodule
