module oe(input [7:0] a, output [7:0] y, output [3:0] z); assign y = a + 1; assign z = a[5:2]; endmodule
module nn_out_expr(input clk, input [7:0] a, output [11:0] q, output [5:0] r); wire [2:0] h; oe u(.a(a), .y({q[3:0], h, r[5]}), .z(r[3:0])); assign q[11:4] = {5'd0, h}; assign r[4] = 0; endmodule
