`timescale 1ns / 1ps

module FIFO #(
    MEM_SIZE = 6, 
    WORD_SIZE = 4, 
    localparam ADDR_SIZE = $clog2(MEM_SIZE)
)
(   
    input clk, reset, enable, write_mode, read_mode,
    input [WORD_SIZE-1:0] data_in,
    output reg full, empty, valid, 
    output reg [WORD_SIZE-1:0] data_out
);
reg [WORD_SIZE-1:0] mem [0:MEM_SIZE-1];
reg [ADDR_SIZE-1:0] write_pointer, read_pointer;
reg [ADDR_SIZE-1:0] write_pointer_next, read_pointer_next;
reg full_next, empty_next;

integer i;
initial
begin 
    full <= 0; full_next <= 0;
    empty <= 1; empty_next <= 1;
    write_pointer <= {ADDR_SIZE{1'b0}};
    read_pointer <= {ADDR_SIZE{1'b0}};
    write_pointer_next <= {ADDR_SIZE{1'b0}};
    read_pointer_next <= {ADDR_SIZE{1'b0}};
    valid <= 0;
    data_out <= {WORD_SIZE{1'b0}};
    for (i = 0; i < MEM_SIZE; i = i + 1)
        mem[i] <= {WORD_SIZE{1'b0}};
end

// Операция записи
always@(posedge clk)
    if (write_mode && enable && !full)
        mem[write_pointer] <= data_in;

// Операция чтения
always@(posedge clk)
    if (reset)
         begin
            valid <= 0;
            data_out <= {WORD_SIZE{1'b0}};
         end
     else 
        if (enable && read_mode && !empty)
            begin
                valid <= 1;
                data_out <= mem[read_pointer];
            end
        else
            valid <= 0;
// Блок управления указателями и флагами
always@(posedge clk)
    if (reset)
         begin
            write_pointer <= {ADDR_SIZE{1'b0}};
            read_pointer <= {ADDR_SIZE{1'b0}};
            full <= 0;
            empty <= 1;
         end
    else if (enable)
        begin 
             write_pointer <= write_pointer_next;
             read_pointer <= read_pointer_next;
             full <= full_next;
             empty <= empty_next;
        end
function [ADDR_SIZE-1:0] next(input [ADDR_SIZE-1:0] pointer);
    if (pointer == MEM_SIZE-1)
        next = {ADDR_SIZE{1'b0}};
    else
        next = pointer + 1;
endfunction
// Блок формирования следующих значений
reg [1:0] operation;
localparam NONE = 0, READ = 1, WRITE = 2, READ_AND_WRITE = 3;
always@*
begin
    case({write_mode, read_mode})
        2'b01: operation <= !empty ? READ : NONE;
        2'b10: operation <= !full ? WRITE : NONE;
        2'b11: case({full, empty})
                    2'b10: operation <= READ;
                    2'b01: operation <= WRITE;
                    default: operation <= READ_AND_WRITE;
               endcase
        default: operation <= NONE;
    endcase    
    case(operation)
        NONE: begin
            full_next <= full;
            empty_next <= empty;
            write_pointer_next <= write_pointer;
            read_pointer_next <= read_pointer;
        end
        READ: begin
            full_next <= 1'b0;
            empty_next <= write_pointer == read_pointer_next;
            write_pointer_next <= write_pointer;
            read_pointer_next <= next(read_pointer);
        end
        WRITE: begin
            full_next <= write_pointer_next == read_pointer;
            empty_next <= 1'b0;
            write_pointer_next <= next(write_pointer);
            read_pointer_next <= read_pointer;
        end
        READ_AND_WRITE:
            begin
                full_next <= full;
                empty_next <= empty;
                write_pointer_next <= next(write_pointer);
                read_pointer_next <= next(read_pointer);
            end
    endcase
end
endmodule
