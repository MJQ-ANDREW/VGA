`timescale 1ns / 1ps


`define WIDTH 800 // ширина экрана в пикселях
`define H_FRONT_PORCH 56 // число тактов FRONT_PORCH по горизонтали
`define H_BACK_PORCH 64 // число тактов BACK_PORCH по горизонтали
`define H_SYNC 120 // число тактов импульса сигнала синхронизации по горизонтали
`define HEIGHT 600 // высота экрана в пикселях
`define V_FRONT_PORCH 37 // число тактов FRONT_PORCH по вертикали
`define V_BACK_PORCH 23 // число тактов BACK_PORCH по вертикали
`define V_SYNC 6 // число тактов импульса сигнала синхронизации по вертикали
`define RESET 4'd0
`define HOR_PERIOD 4'd1
`define H_NOT_ACTIVE_PERIOD 4'd2
`define V_NOT_ACTIVE_PERIOD 4'd3
`define COLOR_BIT_SIZE 3 // Число бит, требуемых для кодирования цвета

module VGA(
    input clk, // Синхросигнал
    input [`COLOR_BIT_SIZE-1:0] mem_data, // Цвет текущего пикселя, который приходит из памяти
    output reg [$clog2(`WIDTH * `HEIGHT)-1:0] mem_addr, // Адрес для взятия пикселя из памяти
    output [3:0] vgaRed, // Глубина красного цвета, закодированного четырьмя битами
    output [3:0] vgaGreen, // Глубина зелёного цвета, закодированного четырьмя битами
    output [3:0] vgaBlue, // Глубина синего цвета, закодированного четырьмя битами
    output reg Hsync, // Выход для сигнала горизонтальной синхронизации
    output reg Vsync, // Выход для сигнала вертикальной синхронизации
    output reg vgaBegin, // Сигнал о начале отрисовки кадра
    output reg vgaEnd // Сигнал об окончании отрисовки кадра
);
reg [`COLOR_BIT_SIZE-1:0] vgaColor; 
assign vgaRed = vgaColor[2] ? 4'hF : 0;
assign vgaGreen = vgaColor[1] ? 4'hF : 0;
assign vgaBlue = vgaColor[0] ? 4'hF : 0;
reg vga_clk; 
reg [$clog2(`WIDTH + `H_FRONT_PORCH + `H_SYNC + `H_BACK_PORCH)-1:0] H_counter; 
reg [$clog2(`HEIGHT + `V_FRONT_PORCH + `V_SYNC + `V_BACK_PORCH)-1:0] V_counter; 
reg [1:0] state; 

always@(posedge clk)
    vga_clk <= ~vga_clk;
    
initial
    begin
        vga_clk <= 0; 
        vgaColor <= 0;
        Hsync <= 0;
        Vsync <= 0;
        state <= `RESET;
    end
always@(posedge vga_clk)
    begin
        case(state)
            `RESET:
                begin
                    mem_addr <= 0;
                    V_counter <= 0;
                    H_counter <= 0;
                    vgaBegin <= 1;
                    vgaEnd <= 0;
                    vgaColor <= 0;
                    state <= `HOR_PERIOD;
                end
            `HOR_PERIOD:
                begin
                    if (H_counter == `WIDTH)
                        begin
                            vgaColor <= 0;
                            state <= `H_NOT_ACTIVE_PERIOD;
                        end
                    else
                        begin
                            if (V_counter < `HEIGHT)
                                begin
                                    vgaColor <= mem_data;
                                    if (mem_addr < `WIDTH * `HEIGHT)
                                        mem_addr <= mem_addr + 1; 
                                    else
                                        mem_addr <= 0;
                                end
                            H_counter <= H_counter + 1;
                        end
                    vgaBegin <= 0; 
                end
            `H_NOT_ACTIVE_PERIOD:
                if (H_counter == `WIDTH + `H_FRONT_PORCH - 1 || H_counter == `WIDTH + `H_FRONT_PORCH + `H_SYNC - 1)
                    begin
                        Hsync <= ~Hsync;
                        H_counter <= H_counter + 1;
                    end
                else
                    if (H_counter == `WIDTH + `H_FRONT_PORCH + `H_SYNC + `H_BACK_PORCH - 1)
                        state <= `V_NOT_ACTIVE_PERIOD;
                    else
                        H_counter <= H_counter + 1;
            `V_NOT_ACTIVE_PERIOD:
                if (V_counter == `HEIGHT + `V_FRONT_PORCH + `V_SYNC + `V_BACK_PORCH - 1)
                    begin
                        state <= `RESET;
                        vgaEnd <= 1; 
                    end
                else
                    begin
                        if (V_counter == `HEIGHT + `V_FRONT_PORCH - 1 ||
                            V_counter == `HEIGHT + `V_FRONT_PORCH + `V_SYNC - 1)
                        Vsync <= ~Vsync;
                        H_counter <= 0; 
                        V_counter <= V_counter + 1;
                        state <= `HOR_PERIOD;
                    end
        endcase

    end

endmodule  
