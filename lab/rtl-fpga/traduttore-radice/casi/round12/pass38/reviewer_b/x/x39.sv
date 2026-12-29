
module x39(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
let mx(x, y) = x > y ? x : y; assign q = mx(a, b); assign r = mx(v[0], mx(v[1], v[2]));
endmodule
