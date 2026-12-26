module s(input [15:0] x, output [15:0] y); assign y = x; endmodule
module t(input signed [3:0] a, input [7:0] b, output [15:0] q);
s u(b + a**3, q);
endmodule
