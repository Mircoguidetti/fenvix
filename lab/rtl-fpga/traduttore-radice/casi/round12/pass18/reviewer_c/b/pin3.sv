module m(input [7:0] i, output [7:0] o, output c); assign {c,o} = i + 1; endmodule
module t(input [3:0] a, input signed [3:0] b, output [15:0] x, output [3:0] h,l, output c,d); m k(b+a, x, c); m n(a-b, {h,l}, d); endmodule
