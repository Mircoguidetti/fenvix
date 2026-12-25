module m #(parameter W=2) (input [W-1:0] i, input e, output [W-1:0] o, output z); assign o = e ? ~i : i; assign z = ^i; endmodule
module t(input [7:0] a, input e, input [3:0] f, output [7:0] x, y, output [3:0] z, zz); m k[3:0](a, e, x, z); m l[0:3](a, f, y, zz); endmodule
