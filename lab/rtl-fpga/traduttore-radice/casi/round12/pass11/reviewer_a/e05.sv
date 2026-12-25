module e05u #(parameter N = 8)(input clk, input [7:0] m [4], input [1:0] i, output reg [7:0] y);
 always @(posedge clk) y <= m[i ^ 2'(N)] / m[i];
endmodule
module e05(input clk, input [7:0] a, b, input [1:0] i, output [7:0] y, z);
 reg [7:0] m [4]; always @(posedge clk) m[a[1:0]] <= b & 8'h83;
 e05u #(0) one (.clk(clk), .m(m), .i(i), .y(y));
 e05u #(1) two (.clk(clk), .m(m), .i(i), .y(z));
endmodule
