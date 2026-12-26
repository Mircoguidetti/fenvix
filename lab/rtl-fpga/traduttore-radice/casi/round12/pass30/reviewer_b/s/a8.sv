// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output reg [7:0] y, output reg c); reg [8:0] t; always @(*) begin case(op) 0: t=a+b; 1: t=a-b; 2: t={1'b0,a}; 3: t={a,1'b0}; endcase {c,y}=t; if(c) y=8'hff; end endmodule
