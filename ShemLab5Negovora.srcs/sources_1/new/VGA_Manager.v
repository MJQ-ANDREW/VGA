`timescale 1ns / 1ps


`define CHAR_WIDTH 9 // Ширина буквы (в пикселях)
`define CHAR_HEIGHT 12 // Высота буквы (в пикселях)
`define SPACE_HOR 12 // Размер отступа для вывода по горизонтали в пикселях
`define SPACE_VER 9 // Размер отступа для начального вывода по вертикали в пикселях
`define KERNING 3 // Размер отступа между строками и символами в строке в пикселях
`define A 5'd10 // Адрес, по которому в памяти алфавита расположен символ "A"
`define B 5'd11 // Адрес, по которому в памяти алфавита расположен символ "B"
`define C 5'd12 // Адрес, по которому в памяти алфавита расположен символ "C"
`define D 5'd13 // Адрес, по которому в памяти алфавита расположен символ "D"
`define E 5'd14 // Адрес, по которому в памяти алфавита расположен символ "E"
`define F 5'd15 // Адрес, по которому в памяти алфавита расположен символ "F"
`define L 5'd16 // Адрес, по которому в памяти алфавита расположен символ "L"
`define O 5'd17 // Адрес, по которому в памяти алфавита расположен символ "O"
`define R 5'd18 // Адрес, по которому в памяти алфавита расположен символ "R"
`define S 5'd19 // Адрес, по которому в памяти алфавита расположен символ "S"
`define T 5'd20 // Адрес, по которому в памяти алфавита расположен символ "T"
`define U 5'd21 // Адрес, по которому в памяти алфавита расположен символ "U"
`define COLON 5'd22 // Адрес, по которому в памяти алфавита расположен символ ":"
`define SCREAMER 5'd23 // Адрес, по которому в памяти алфавита расположен символ восклицательного знака
`define SPACE 5'd24 // Адрес, по которому в памяти алфавита расположен символ пробела
`define RESULT_VGA_STR_SIZE 16 // Размер строки (в количестве символов) в случае вывода результата
`define ERROR_VGA_STR_SIZE 8 // Размер строки (в количестве символов) в случае вывода ошибки
`define MAX_STRING_SIZE 19 // Максимальный размер строки (в количестве символов)
`define S0 4'd0
`define S1 4'd1
`define S2 4'd2
`define S3 4'd3
`define S4 4'd4
`define S5 4'd5
`define S6 4'd6
`define S7 4'd7
`define SHIFT_1 4'd9
`define SHIFT_2 4'd10
`define SHIFT_3 4'd11
`define SHIFT_4 4'd12
`define SHIFT_5 4'd13
`define CLEAR_1 4'd14
`define CLEAR_2 4'd15
module VGA_Manager #(   
    parameter ALPHABET_SIZE = 25, // Количество символов в алфавите по умолчанию
    parameter COLOR_COUNT = 4 // Количество цветов по умолчанию для отображения
)
(
    input clk, // Синхросигнал
    input [31:0] result_in, // Шина для получения результата с выхода основного автомата
    input error_in, // Шина для получения ошибки с выхода основного автомата
    input ready_to_change, // Сигнал о том, что на вход пришли новые данные, которые следует отобразить
    input vgaBegin, // Вход для сигнала о начале отрисовки кадра
    input vgaEnd, // Вход для сигнала об окончании отрисовки кадра
    input [$clog2(`WIDTH * `HEIGHT)-1:0] mem_addr_in, // Вход для адреса ячейки памяти, из которой будет осуществляться чтение
    output [`COLOR_BIT_SIZE-1:0] mem_data_out // Выход, на который будет подано значение из ячейки памяти (цвет пикселя по запрошенному адресу)
);
reg [3:0] state; 
localparam MAX_PIXEL_COUNT = `WIDTH * `HEIGHT; // Общее количество пикселей на экране
localparam STR_WITH_KERNING_PIXEL_COUNT = `WIDTH * (`CHAR_HEIGHT + `KERNING); // Количество пикселей, на которое необходимо сдвинуть кадр
reg [31:0] result_reg; // Внутренний регистр для хранения результата с выхода основного автомата
reg [$clog2(COLOR_COUNT)-1:0] error_reg; // Внутренний регистр для хранения ошибки с выхода основного автомата
reg [$clog2(`WIDTH)-1:0] x0; // Регистр для хранения координаты (по оси абсцисс) начала размещения очередного символа строки
reg [$clog2(`HEIGHT)-1:0] y0; // Регистр для хранения координаты (по оси ординат) начала размещения очередного символа строки
reg [$clog2(`CHAR_WIDTH)-1:0] x_char; // Координата (по оси абсцисс) пикселя внутри символа при размещении одного символа
reg [$clog2(`CHAR_HEIGHT)-1:0] y_char; // Координата (по оси ординат) пикселя внутри символа при размещении одного символа
reg [$clog2(`MAX_STRING_SIZE)-1:0] char_counter; // Счётчик символов в строке
reg [0:$clog2(ALPHABET_SIZE)-1] string_reg [0:`MAX_STRING_SIZE-1]; // Регистр для хранения размещаемой в памяти строки
reg [`COLOR_BIT_SIZE-1:0] char_color_list [0:`MAX_STRING_SIZE]; // Регистр для хранения цветов символов в размещаемой строке (в порядке их следования в строке)
reg [$clog2(`MAX_STRING_SIZE)-1:0] string_size; // Регистр для хранения размера текущей размещаемой строки
reg [0:`CHAR_WIDTH-1] char_reg [0:`CHAR_HEIGHT-1]; // Регистр для хранения текущего размещаемого символа
reg [`COLOR_BIT_SIZE-1:0] color_reg; // Регистр для хранения цвета текущего размещаемого символа
reg [`COLOR_BIT_SIZE-1:0] color_arr [0:COLOR_COUNT-1]; // Регистр для хранения всех возможных цветов для отображения
reg [0:`CHAR_WIDTH-1] alphabet [0:`CHAR_HEIGHT-1] [0:ALPHABET_SIZE-1]; // Регистр для хранения всех символов, из которых может состоять строка для отображения
reg [$clog2(MAX_PIXEL_COUNT)-1:0] frame_buf_addr; // Регистр для хранения адреса ячейки памяти, из которой производится чтение
reg [`COLOR_BIT_SIZE-1:0] frame_buf_data_in; // Регистр для хранения данных, которые требуют записи в память
wire [`COLOR_BIT_SIZE-1:0] frame_buf_data_out; // Шина для выходного значения, считанного из памяти
reg frame_buf_we; // Регистр сигнала, разрешающего запись в память
reg [$clog2(MAX_PIXEL_COUNT):0] pixel_counter; // Счётчик пикселей
blk_mem_gen_0 frame_buf
(
    // Порт А используется для работы с текущем модулем
    .clka(clk), // синхросигнал для порта А
    .wea(frame_buf_we), // сигнал, разрешающий запись в память и чтение из памяти по порту А
    .addra(frame_buf_addr), // адрес для работы с портом А
    .dina(frame_buf_data_in), // значение для загрузки в память по порту А
    .douta(frame_buf_data_out), // значение из памяти по порту А
    // Порт В используется для работы с модулем VGA
    .clkb(clk), // синхросигнал для порта В
    .enb(1'b1),
    .web(1'b0), // сигнал, разрешающий чтение из памяти по порту В
    .addrb(mem_addr_in), // адрес для работы с портом В
    .dinb(0), // значение для загрузки в память по порту В
    .doutb(mem_data_out) // значение из памяти по порту В
);
integer i, j, k; 
initial
begin
    $readmemb("colors.mem", color_arr);
    $readmemb("alphabet.mem", alphabet);
    for (i = 0; i < `MAX_STRING_SIZE; i = i + 1)
    begin
        string_reg[i] <= 0;
        char_color_list[i] <= 0;
    end
    for (j = 0; j < `CHAR_HEIGHT; j = j + 1)
        char_reg[j] <= 0;
    color_reg <= 0;
    result_reg <= 0;
    error_reg <= 0;
    x0 <= `SPACE_HOR;
    y0 <= `SPACE_VER;
    frame_buf_addr <= 0;
    frame_buf_data_in <= 0;
    frame_buf_we <= 0;
    state <= `S0;
end
always@(posedge clk)
    begin: main
        case(state)
            `S0:
                begin
                    char_counter <= 0;
                    x0 <= `SPACE_HOR;
                    state <= `S1;
                end
            `S1: if (ready_to_change)
                begin
                    result_reg <= result_in;
                    error_reg <= error_in;
                    state <= `S2;
                end
            `S2: begin
                    if (error_reg != 0)
                    begin
                        string_reg[0] <= `E;
                        string_reg[1] <= `R;
                        string_reg[2] <= `R;
                        string_reg[3] <= `O;
                        string_reg[4] <= `R;
                        string_reg[5] <= `SPACE;
                        string_reg[6] <= error_reg;
                        string_reg[7] <= `SCREAMER;
                        string_size <= `ERROR_VGA_STR_SIZE;
                        for (i = 0; i < `ERROR_VGA_STR_SIZE; i = i + 1)
                            if (i == 6)
                                char_color_list[6] = color_arr[error_reg]; 
                            else
                                char_color_list[i] = color_arr[0]; 
                    end
                    else
                        begin
                            string_reg[0] <= `R;
                            string_reg[1] <= `E;
                            string_reg[2] <= `S;
                            string_reg[3] <= `U;
                            string_reg[4] <= `L;
                            string_reg[5] <= `T;
                            string_reg[6] <= `COLON;
                            string_reg[7] <= `SPACE;
                            string_reg[8] <= result_reg[31-:4];
                            string_reg[9] <= result_reg[27-:4];
                            string_reg[10] <= result_reg[23-:4];
                            string_reg[11] <= result_reg[19-:4];
                            string_reg[12] <= result_reg[15-:4];
                            string_reg[13] <= result_reg[11-:4];
                            string_reg[14] <= result_reg[7-:4];
                            string_reg[15] <= result_reg[3-:4];
                            string_size <= `RESULT_VGA_STR_SIZE;
                            for (k = 0; k < `RESULT_VGA_STR_SIZE; k = k + 1)
                                char_color_list[k] = color_arr[0];
                        end
                    state <= `S3;
                end
            `S3: if (char_counter == string_size)
                    begin
                        y0 <= y0 + `CHAR_HEIGHT + `KERNING; 
                        state <= `S6;
                    end
                else 
                    if (y0 + `CHAR_HEIGHT >= `HEIGHT)
                    begin
                        y0 <= y0 - `CHAR_HEIGHT - `KERNING;
                        frame_buf_addr <= STR_WITH_KERNING_PIXEL_COUNT; 
                        pixel_counter <= STR_WITH_KERNING_PIXEL_COUNT; 
                        state <= `SHIFT_1;
                    end
                else
                begin
                    for (i = 0; i < `CHAR_HEIGHT; i = i + 1)
                        char_reg[i] <= alphabet[i][string_reg[char_counter]];
                    color_reg <= char_color_list[char_counter];
                    x_char <= 0; y_char <= 0;
                    pixel_counter <= y0 * `WIDTH + x0;
                    state <= `S4;
                end
            `SHIFT_1: if (pixel_counter < MAX_PIXEL_COUNT)
                    state <= `SHIFT_2;
                else
                begin
                    frame_buf_we <= 1;
                    frame_buf_addr <= MAX_PIXEL_COUNT -
                    STR_WITH_KERNING_PIXEL_COUNT - 1; 
                    state <= `CLEAR_1;
                end
            `SHIFT_2:
                begin
                    frame_buf_data_in <= frame_buf_data_out;
                    frame_buf_we <= 1;
                    frame_buf_addr <= pixel_counter - STR_WITH_KERNING_PIXEL_COUNT; 
                    pixel_counter <= pixel_counter + 1;
                    state <= `SHIFT_3;
                end
            `SHIFT_3:
                begin
                    frame_buf_we <= 0; 
                    state <= `SHIFT_4;
                end
            `SHIFT_4:
                begin
                    frame_buf_addr <= pixel_counter; 
                    state <= `SHIFT_1;
                end
            `CLEAR_1:
                begin
                    if (frame_buf_addr < MAX_PIXEL_COUNT-1)
                    begin
                        frame_buf_data_in <= 0; 
                        frame_buf_we <= 0;
                        state <= `CLEAR_2;
                    end
                    else
                    begin
                        frame_buf_we <= 0; 
                        state <= `S3;
                    end
                end

            `CLEAR_2:
                begin
                    frame_buf_addr <= frame_buf_addr + 1; 
                    frame_buf_we <= 1;
                    state <= `CLEAR_1;
                end
            `S4:
                if (y_char == `CHAR_HEIGHT)
                begin
                    frame_buf_we <= 0;
                    char_counter <= char_counter + 1; 
                    x0 <= x0 + `CHAR_WIDTH + `KERNING; 
                    state <= `S3;
                end
                else
                    if (x_char == `CHAR_WIDTH)
                    begin
                        frame_buf_we <= 0;
                        y_char <= y_char + 1;
                        x_char <= 0;
                        pixel_counter <= pixel_counter + `WIDTH - `CHAR_WIDTH; 
                    end
                    else
                    begin
                        frame_buf_we <= 1;
                        frame_buf_data_in <= char_reg[y_char][x_char] ? color_reg : 0; 
                        frame_buf_addr <= pixel_counter;
                        state <= `S5;
                    end

            `S5:
                begin
                    x_char <= x_char + 1; 
                    pixel_counter <= pixel_counter + 1; 
                    state <= `S4;
                end

            `S6:
            if (vgaBegin)
                state <= `S7;
            `S7:
            if (vgaEnd)
                state <= `S0;
        endcase
    end
endmodule
