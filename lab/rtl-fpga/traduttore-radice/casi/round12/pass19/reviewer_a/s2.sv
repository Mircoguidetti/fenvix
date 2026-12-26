module pv #(parameter logic [0:3] SEL = 0)(input [3:0] a, output y); assign y = |(a & SEL); endmodule
module t_u1(input clk, input [2:0] a, output bad); typedef logic [1:0][1:0][3:0] cube; cube q; assign q = cube'{default: 4'd5}; assign bad = q != 16'h5555; endmodule
module t_u2(input clk, input [2:0] a, output bad); typedef logic [1:0][1:0][3:0] cube; cube q; always_ff @(posedge clk) if (a[0]) q <= cube'{default: {1'b0, a}}; else q <= '0; logic [2:0] p; always_ff @(posedge clk) p <= a; assign bad = q != (p[0] ? {4{1'b0, p}} : 16'd0); endmodule
module t_u3(input clk, input [2:0] a, output bad); typedef struct packed { logic [3:0] x, y; } s; typedef struct packed { s [1:0] l; s m; } st; st q; assign q = st'{default: 4'd5}; assign bad = q != 24'h555555; endmodule
module t_u4(input clk, input [2:0] a, output bad); typedef logic [1:0][1:0][3:0] cube; wire [15:0] q = a[0] ? cube'{default: 4'd5} : 16'h5555; assign bad = q != 16'h5555; endmodule
module t_u5(input clk, input [2:0] a, output bad); wire y; pv #(.SEL('{1, 0, 0, 0})) u({a, 1'b0}, y); assign bad = y != a[2]; endmodule
module t_u6(input clk, input [2:0] a, output bad); typedef logic [0:2] up; up q; assign q = up'{1, 0, 0}; assign bad = q[0] != 1; endmodule
module t_u7(input clk, input [2:0] a, output bad); typedef logic [1:0][1:0][3:0] cube; cube q; assign q = cube'{'{default: 4'd5}, '{default: 4'd5}}; assign bad = q != 16'h5555; endmodule
module t_u8(input clk, input [2:0] a, output bad); typedef logic [1:0][1:0][3:0] cube; cube q; assign q = '{1: '{default: 4'd5}, default: 4'd5}; assign bad = q != 16'h5555; endmodule
