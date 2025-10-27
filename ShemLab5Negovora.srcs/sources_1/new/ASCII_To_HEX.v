`timescale 1ns / 1ps


module ASCII_To_HEX(
    input [7:0] in,
    output reg [3:0] out,
    output reg err
    );
    
initial 
begin 
    out <= 0;
    err <= 0;
end
always@(in)
begin
    out <= 0;
    err <= 0;
    case(in)    
        8'h30: out <= 4'h0;
        8'h31: out <= 4'h1;
        8'h32: out <= 4'h2;
        8'h33: out <= 4'h3;
        8'h34: out <= 4'h4;
        8'h35: out <= 4'h5;
        8'h36: out <= 4'h6;
        8'h37: out <= 4'h7;
        8'h38: out <= 4'h8;
        8'h39: out <= 4'h9;
        8'h41: out <= 4'hA;
        8'h42: out <= 4'hB;
        8'h43: out <= 4'hC;
        8'h44: out <= 4'hD;
        8'h45: out <= 4'hE;
        8'h46: out <= 4'hF;
        8'h0D: begin out <= 0; end
        8'h52: begin out <= 0; end
        default: err <= 1;
    endcase
end
        
    
endmodule
