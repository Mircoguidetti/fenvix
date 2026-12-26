module s(input clk, input a, output reg q); wire x = ~a; always @(posedge clk) q <= $rose(x); endmodule
module t(input clk, input [3:0] a, output [3:0] q);
s u[3:0](clk, a, q);
endmodule
