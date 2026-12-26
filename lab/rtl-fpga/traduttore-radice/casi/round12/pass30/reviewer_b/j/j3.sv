// t - clk=2
module t(input clk, input [15:0] x, input y, input [7:0] a, output reg [7:0] q); always @(posedge clk) if({x,y,x}>=33'h1234) begin if(x==16'h1000) q<=a; else q<=q+1; end endmodule
