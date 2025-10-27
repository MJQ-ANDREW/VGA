`timescale 1ns / 1ps


module UART#(
    localparam CLOCK_RATE = 100_000_000, 
    localparam BAUD_RATE = 9600, 
    localparam ERROR_COUNT = 2, // Количество возможных ошибок основного автомата
    localparam DIGIT_COUNT = 4 // Разрядность входных данных, представленных в 16-ричном виде
)(
    input clk, 
    input RsRx, 
    output RsTx,
    output [3:0] vgaRed, 
    output [3:0] vgaGreen, 
    output [3:0] vgaBlue, 
    output Hsync, 
    output Vsync
);


wire [15:0] FSM_Data_Input; 
wire RI; 
wire RO; 
wire [31:0] FSM_Data_Output; 
wire err; 
wire reset;

UART_Input_Manager #(.DIGIT_COUNT(DIGIT_COUNT)) uart_input_manager(
    .clk(clk), 
    .reset(reset),
    .RsRx(RsRx),
    .out(FSM_Data_Input),
    .ready_out(RI) 
);

algor aut(
    .clk(clk),
    .re(reset),
    .RI(RI),
    .RO(RO),
    .data(FSM_Data_Input),
    .res(FSM_Data_Output),
    .err(err)
);
wire vgaBegin, vgaEnd;
wire [2:0] mem_data;
wire [$clog2(800 * 600)-1:0] mem_addr;
VGA_Manager VGA_Manager 
(
    .clk(clk), // Синхросигнал
    .result_in(FSM_Data_Output), // Шина для получения результата с выхода основного автомата
    .error_in(err), // Шина для получения ошибки с выхода основного автомата
    .ready_to_change(RO), // Сигнал о том, что на вход пришли новые данные, которые следует отобразить
    .vgaBegin(vgaBegin), // Вход для сигнала о начале отрисовки кадра
    .vgaEnd(vgaEnd), // Вход для сигнала об окончании отрисовки кадра
    .mem_addr_in(mem_addr), // Вход для адреса ячейки памяти, из которой будет осуществляться чтение
    .mem_data_out(mem_data) // Выход, на который будет подано значение из ячейки памяти (цвет пикселя по запрошенному адресу)
);

VGA VGA(
    .clk(clk), // Синхросигнал
    .mem_data(mem_data), // Цвет текущего пикселя, который приходит из памяти
    .mem_addr(mem_addr), // Адрес для взятия пикселя из памяти
    .vgaRed(vgaRed), // Глубина красного цвета, закодированного четырьмя битами
    .vgaGreen(vgaGreen), // Глубина зелёного цвета, закодированного четырьмя битами
    .vgaBlue(vgaBlue), // Глубина синего цвета, закодированного четырьмя битами
    .Hsync(Hsync), // Выход для сигнала горизонтальной синхронизации
    .Vsync(Vsync), // Выход для сигнала вертикальной синхронизации
    .vgaBegin(vgaBegin), // Сигнал о начале отрисовки кадра
    .vgaEnd(vgaEnd) // Сигнал об окончании отрисовки кадра
);

wire error_mode; assign error_mode = err == 0;

UART_Output_Manager #(.ERROR_COUNT(ERROR_COUNT)) uart_output_manager(
    .clk(clk), 
    .reset(reset),
    .ready_in(RO), //RO
    .data_in(FSM_Data_Output), //FSM_Data_Output
    .error_in(err),
    .error_mode(error_mode),
    .RsTx(RsTx)
);

endmodule
