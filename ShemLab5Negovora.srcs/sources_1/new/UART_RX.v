`timescale 1ns / 1ps


module UART_RX # (
parameter CLOCK_RATE = 100_000_000, 
parameter BAUD_RATE = 9600 
)
(
    input clk, 
    input rx, 
    input reset,
    output reg UART_RX_Ready_Out, 
    output reg [7:0] UART_RX_Data_Out 
);
reg [1:0] state; 
reg [3:0] bit_counter; 
reg [$clog2(CLOCK_RATE / BAUD_RATE) - 1:0] baud_counter; 
wire baud_flag; 
assign baud_flag = baud_counter == CLOCK_RATE / BAUD_RATE / 2;

localparam RESET = 0, WAIT_START_BIT = 1, LOAD_BIT = 2;

initial
begin
    state = RESET; 
    baud_counter = 0;
    bit_counter = 0;
    UART_RX_Data_Out = 0;
    UART_RX_Ready_Out = 0;
end

reg [2:0] major_buf = 0;
wire major_out = major_buf[0] & major_buf[1] | major_buf[0] & major_buf[2] | major_buf[1] & major_buf[2];

always@(posedge clk)
    major_buf <= {major_buf[1:0], rx};
    
always@(posedge clk)
begin
    if(reset)
        state <= RESET;
    case(state)
            RESET: 
                begin
                bit_counter <= 0;
                baud_counter <= 0;
                UART_RX_Data_Out <= 0;
                UART_RX_Ready_Out <= 0;
                state <= WAIT_START_BIT;
                end
            WAIT_START_BIT:
 
            if (baud_flag)
                if (~major_out) begin
                    state <= LOAD_BIT;
                    bit_counter <= bit_counter + 1; 
                    end
            LOAD_BIT: 

                if (baud_flag)
                    if (bit_counter == 9)
                    begin
                        if (major_out) 
                            UART_RX_Ready_Out <= 1; 
                        state <= RESET;
                    end
                    else
                    begin
                        UART_RX_Data_Out <= {major_out, UART_RX_Data_Out[7:1]};
                        bit_counter <= bit_counter + 1; 
                    end
    endcase

    baud_counter = baud_counter == CLOCK_RATE / BAUD_RATE - 1 ? {$clog2(CLOCK_RATE / BAUD_RATE){1'b0}} : baud_counter + 1;
        
end
endmodule
