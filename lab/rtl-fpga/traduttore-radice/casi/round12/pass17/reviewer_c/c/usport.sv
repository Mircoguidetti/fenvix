module s(input signed [7:0] a, output signed [7:0] y); assign y = a >>> 1; endmodule
module t(input [7:0] a, input signed [3:0] b, output [15:0] y, z); s u(a, y); s v(b, z); endmodule
