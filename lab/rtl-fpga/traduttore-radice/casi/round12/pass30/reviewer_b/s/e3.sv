// t - clk=2
module t(input clk, input [2:0] f3, input [7:0] a, output reg tk); always @(*) case(f3) 3'd0:tk=a[0]; 3'd1:tk=a[1]; 3'd4:tk=a[2]; 3'd5:tk=a[3]; 3'd6:tk=a[4]; 3'd7:tk=a[5]; 3'd2,3'd3:tk=0; endcase endmodule
