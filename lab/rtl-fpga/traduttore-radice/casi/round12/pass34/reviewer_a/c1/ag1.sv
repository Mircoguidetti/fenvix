module s #(parameter W=8)(input signed [W-1:0] v, input [15:0] b, output [15:0] y, output [31:0] z); assign y = b + 16'(v >>> 2); assign z = b + 32'(v / 3); endmodule
module t(input signed [7:0] v, input signed [11:0] x, input [15:0] b, output [15:0] y, y2, output [31:0] z, z2); s #(8) u(.v,.b,.y,.z); s #(12) w(.v(x),.b,.y(y2),.z(z2)); endmodule
