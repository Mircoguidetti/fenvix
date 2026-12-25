module m(input signed [7:0] i, output signed [7:0] o); assign o = i >>> 1; endmodule
module t(input [3:0] a, input signed [3:0] b, output [15:0] x, y, z); m k(b, x); m l(a+b, y); m n($signed(a), z); endmodule
