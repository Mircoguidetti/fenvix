// t - clk=2
module t(input clk, input rst, input [7:0] a, output reg [7:0] q); reg [19:0] c; always @(posedge clk) if(rst) c<=0; else if(c<20'd500000) c<=c+1; else begin c<=0; q<=a; end endmodule
