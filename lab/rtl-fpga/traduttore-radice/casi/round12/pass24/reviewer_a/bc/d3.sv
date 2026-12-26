module d3(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; bit [15:0] g; assign g = u + t;
logic [1:0][15:0] p; assign p = '{2{u + 16'(s >>> 2)}}; assign e1 = p != {g, g}; wire [15:0] r; assign r = {<<8{u + 16'(s >>> 2)}}; assign e2 = r != {g[7:0], g[15:8]}; wire [15:0] z; assign z = {>>{16'(u + 16'(s >>> 2))}}; assign e3 = z != g; assign {e4,e5} = 0; assign o = 0;
endmodule
