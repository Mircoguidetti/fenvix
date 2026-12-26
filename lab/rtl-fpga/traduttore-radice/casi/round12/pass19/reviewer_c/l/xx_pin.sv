module s(input [2:0] x, input [7:0] d, output [7:0] y); assign y = x ^ d; endmodule
module t(input [2:0] a, input [7:0] d, output [7:0] q);
s u(a / a, d, q);
endmodule
