// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output reg [7:0] q); reg [7:0] t; always @(posedge clk) begin case(op) 0: t=a+b; 1: t=a-b; 2: t=a; 3: t=b; endcase q<=t[7]?8'h7f:t; end endmodule
