module cd(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
wire [15:0] nn; assign nn = u + 16'(s >>> 2) + 16'(s % 5); wire signed [15:0] m5 = s % 5; assign e1 = nn != 16'(g + m5); struct packed {logic [15:0] a; logic [15:0] b;} p; assign p = '{a: u + 16'(s % 5), b: u + 16'(s)}; assign e2 = p.a != 16'(u + m5); wire signed [15:0] sx = s; assign e3 = p.b != 16'(u + sx); struct packed {logic [15:0] a; logic [15:0] b;} q; assign q = '{a: u + 16'(signed'(s[7:4])), b: u + 16'(s * 8'sd3)}; assign e4 = q.b != 16'(u + 16'(s3x)); wire signed [15:0] s3x = s * 8'sd3; assign e5 = 0; assign o = q.a;
endmodule
