module d5(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; bit [15:0] g; assign g = u + t;
logic [7:0] mm [16]; always_ff @(posedge clk) mm[4'(n + 4'(s >>> 2))] <= u; logic [7:0] m2 [16]; wire [3:0] ix = n + t[3:0]; always_ff @(posedge clk) m2[ix] <= u; assign e1 = mm[n] != m2[n]; wire [31:0] y = {16'd0, u} >> (n + 4'(s >>> 1)); wire signed [3:0] t1 = s >>> 1; wire [3:0] sh = n + t1; assign e2 = y != {16'd0, u} >> sh; assign e3 = u[n + 4'(s >>> 1)] != u[sh]; logic [3:0] f1, f2; always_comb begin f1 = 0; repeat (n + 4'(s >>> 1)) f1++; end assign e4 = f1 != sh; assign e5 = (&(u + 16'(s >>> 2))) != &g; assign o = 0;
endmodule
