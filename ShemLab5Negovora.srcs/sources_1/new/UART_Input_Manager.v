`timescale 1ns / 1ps


module UART_Input_Manager #
(
    CLOCK_RATE = 100_000_000, 
    BAUD_RATE = 9600, 
    DIGIT_COUNT = 2 
)
(
    input clk, 
    input RsRx,
    output reg reset,
    output reg [DIGIT_COUNT * 4 - 1 : 0] out, 
    output reg ready_out 
);

wire UART_RX_Ready_Out; 
wire [7:0] UART_RX_Data_Out; 

UART_RX #(.CLOCK_RATE(CLOCK_RATE), .BAUD_RATE(BAUD_RATE)) uart_rx(
    .clk(clk), 
    .rx(RsRx), 
    .UART_RX_Ready_Out(UART_RX_Ready_Out),
    .UART_RX_Data_Out(UART_RX_Data_Out) 
    );
localparam FIFO_MEM_SIZE = 6;
localparam FIFO_DATA_SIZE = 8;

wire [FIFO_DATA_SIZE-1:0] FIFO_data_out; 
wire FIFO_valid;

FIFO 
#(.MEM_SIZE(FIFO_MEM_SIZE), 
.WORD_SIZE(FIFO_DATA_SIZE)) 
FIFO(
    .reset(reset),
    .clk(clk),
    .enable(1'b1),
    .read_mode(1'b1),
    .write_mode(UART_RX_Ready_Out),
    .data_in(UART_RX_Data_Out),
    .data_out(FIFO_data_out),
    .valid(FIFO_valid)
);

localparam ASCII_SIZE = 8;
localparam HEX_SIZE = 4;

wire [HEX_SIZE-1:0] HEX_out;
wire error;

ASCII_To_HEX a1(.in(FIFO_data_out), .out(HEX_out), .err(error));

localparam CR = 8'h0D;
localparam R = 8'h52;
always@(posedge clk)
begin
if (reset) begin
    ready_out <= 0;
    out <= 0;
    reset <= 0;
end
else begin
    if (FIFO_data_out == R)
        reset <= 1;
    else
    begin
        if (FIFO_valid)
        begin
            if (FIFO_data_out == CR)
                ready_out <= 1;
            else if (!error)
                out <= HEX_out;
        end
        else
            ready_out <= 0;
    end
    end
end

initial
begin
    out <= 0;
    reset <= 0;
    ready_out <= 0;
end

endmodule
