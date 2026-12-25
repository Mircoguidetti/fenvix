module e06u #(parameter N = 8)(input clk, input [7:0] m [4], input [1:0] i, output reg [7:0] y);
 always @(posedge clk) y <= m[i ^ 2'(N)] / m[i];
endmodule
module e06(input clk, input [7:0] a, b, input [1:0] i, output [7:0] y);
 reg [7:0] m [4]; always @(posedge clk) m[a[1:0]] <= b & 8'h83;
 e06u #(0) one (.clk(clk), .m(m), .i(i), .y(y));
endmodule
