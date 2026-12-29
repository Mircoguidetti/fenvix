module t(input clk, input [3:0] a, output [3:0] q);
enum logic [3:0] {A=1,B=2} n;
assign q = n;
endmodule
