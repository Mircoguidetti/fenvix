module c3(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
logic [15:0] b [4]; always_comb begin b = '{default: u + 16'(s >>> 2)}; end assign e1 = b[2] != g; struct packed {logic [15:0] x; logic [7:0] y;} p; assign p = '{x: u + 16'(s >>> 2), y: 8'(s / 3)}; assign e2 = p.x != g; struct packed {logic [15:0] x, z;} p2; assign p2 = '{default: u + 16'(s >>> 2)}; assign e3 = p2 != {g, g}; assign e4 = 0; wire [31:0] r = {2{u + 16'(s >>> 2)}}; assign e5 = r != {g, g}; assign o = 0;
endmodule
