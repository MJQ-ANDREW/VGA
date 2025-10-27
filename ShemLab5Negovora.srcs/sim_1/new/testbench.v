`timescale 1ns / 1ps

module testbench();

localparam CLOCK_RATE = 100_000_000;
localparam BAUD_RATE = 9600;
localparam DELAY = 2 * (CLOCK_RATE / BAUD_RATE);

reg clk = 0;
always #1 clk <= ~clk;

reg RsRx;
wire RsTx;

UART UART(
    .clk(clk), 
    .RsRx(RsRx), 
    .RsTx(RsTx)
);

initial
begin   
     test_1();
    
     test_show_stats();              
end

task test_1;
reg test_res; 
begin
    $display("\n[%0t]: Тест 1. Корректная работа", $time);
    @(posedge clk)
    send_data(8'h35);
    #DELAY
    send_data(8'h43);
    #DELAY
    send_data(8'h46);
    test_res = 1;
    test_info(1, test_res);
end  
endtask


task send_data(
    input [7:0] data1
    );
    begin
        @(posedge clk)
        send_package(data1);
        #DELAY
        @(posedge clk)
        send_package(8'h0D);
    end
endtask
task send_package(
    input [7:0] data
    );
    begin
        @(posedge clk)
        RsRx <= 0;
        #DELAY
        @(posedge clk)
        RsRx <= data[0];
        #DELAY
        @(posedge clk)
        RsRx <= data[1]; 
        #DELAY
        @(posedge clk)
        RsRx <= data[2]; 
        #DELAY
        @(posedge clk)
        RsRx <= data[3]; 
        #DELAY
        @(posedge clk)
        RsRx <= data[4]; 
        #DELAY
        @(posedge clk)
        RsRx <= data[5]; 
        #DELAY
        @(posedge clk)
        RsRx <= data[6]; 
        #DELAY
        @(posedge clk)
    
        RsRx <= data[7];
        #DELAY
        @(posedge clk)
        RsRx <= 1;
    end
endtask

localparam COUNT_OF_TESTS = 1;
reg [0:COUNT_OF_TESTS-1] test_register;
initial test_register = {COUNT_OF_TESTS{1'b0}};

task test_info;
input integer test_num;
input test_res;
begin
    test_register[test_num - 1] = test_res;
    if (test_res)
        $display("[%0t]: Тест %0d пройден.", $time, test_num);
    else
        $display("[%0t]: Тест %0d НЕ пройден.", $time, test_num);  
end
endtask

task test_show_stats;
integer i, test_counter;
begin
    $display("\nРезультаты тестирования:");
    test_counter = 0;
    
    for (i = 0; i < COUNT_OF_TESTS; i = i + 1)
    begin
        if (test_register[i])
            $display("Тест %2d пройден.", i+1);
        else
            $display("Тест %2d НЕ пройден.", i+1);    
        test_counter = test_counter + (test_register[i] ? 1 : 0);
    end
    $display("Пройдено тестов: %0d/%0d", test_counter, COUNT_OF_TESTS);  
end
endtask

endmodule

