module m(input signed [3:0] i, output signed [3:0] o, output [3:0] u); assign o = i; assign u = i; endmodule
module t(input [2:0] a, input signed [1:0] b, output [7:0] x, y, z, w); m k(.i(b), .o(x), .u(y)); m l(.i(a), .o(z), .u(w)); endmodule
