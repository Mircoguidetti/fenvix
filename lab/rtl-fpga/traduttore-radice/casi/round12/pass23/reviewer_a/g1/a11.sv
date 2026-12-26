//# a11
module c(input [7:0] a, output [7:0] o); parameter K = 3; localparam J = K * 2; assign o = a + J; endmodule
module t(input clk, input [7:0] a, output [15:0] o); c u(a, o[7:0]); c v(a, o[15:8]); defparam u.K = 9; defparam v.K = u.K + 1; endmodule
