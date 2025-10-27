`timescale 1ns / 1ps


module algor(
    input clk, 
    input [15:0] data,
    input re,
    input RI,
    output reg [31:0] res,
    output reg err,
    output reg RO
    );
reg [15:0] num;
reg [31:0] bufer;
reg [1:0] state;
reg [3:0] cnt_fac, cnt_mul;

initial
    begin
        state <= 2'd0;
        cnt_fac <= 4'd0;
        cnt_mul <= 4'd0;
        num <= 16'd0;
        bufer <= 32'd0;
        res <= 32'd1;
        err <= 1'b0;
        RO <= 1'b0;
    end
    
always@(posedge clk)
    begin
        if (re)
            begin
                state <= 2'd0;
                cnt_fac <= 4'd0;
                cnt_mul <= 4'd0;
                num <= 16'd0;
                bufer <= 32'd0;
                res <= 32'd1;
                err <= 1'b0;
                RO <= 1'b0;
            end
        else
            case(state)
                2'd0:
                    if (RI)
                        begin
                            RO <= 1'b0;
                            cnt_fac <= 4'd0;
                            cnt_mul <= 4'd0;
                            res <= 32'd1;
                            err <= 1'b0;
                            num <= data;
                            state <= 2'd1;
                        end
                2'd1:
                    if (num > 4'd12)
                        begin
                            RO <= 1'b1;
                            err <= 1'b1;
                            state <= 2'd0;
                        end
                    else
                        state <= 2'd2;
                2'd2:
                    if (cnt_fac == num)
                        begin
                            RO <= 1'b1;
                            state <= 2'd0;
                        end
                    else
                        begin
                            bufer <= res;
                            state <= 2'd3;
                        end
                2'd3:
                    if (cnt_mul == cnt_fac)
                        begin
                            cnt_mul = 4'd0;
                            cnt_fac = cnt_fac + 1'b1;
                            state <= 2'd2;
                        end
                    else
                        begin
                            res = res + bufer;
                            cnt_mul = cnt_mul + 1'b1;
                        end
            endcase

end
endmodule
