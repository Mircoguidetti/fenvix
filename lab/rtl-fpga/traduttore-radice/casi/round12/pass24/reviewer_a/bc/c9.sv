module c9(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
logic q; always_comb if ((u + 16'(s >>> 2)) inside {[16'd500:16'd20000]}) q = 1; else q = 0; assign e1 = q != (g >= 500 && g <= 20000); assign e2 = ((u + 16'(s >>> 2)) inside {[16'd500:16'd20000], 16'd5}) != (g >= 500 && g <= 20000 || g == 5); assign e3 = ((u + 16'(s / 3)) inside {[16'd500:16'd20000]}) != (16'(u + s3) >= 500 && 16'(u + s3) <= 20000); wire signed [15:0] s3 = s / 3; assign {e4,e5} = 0; assign o = g;
endmodule
