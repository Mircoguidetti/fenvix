module s(input [7:0] x, a, output [7:0] y); assign y = x ^ a; endmodule
module t(input [7:0] a, output [7:0] q);
wire signed [7:0] z = -128; wire signed [7:0] m = -1;
s u(z / m, a, q);
endmodule
