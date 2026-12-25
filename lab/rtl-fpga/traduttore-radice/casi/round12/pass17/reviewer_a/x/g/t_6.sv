module av #(parameter W = 32) (input signed [W-1:0] s, n, output signed [W-1:0] q); wire signed [W-1:0] z = s; assign q = z / n; endmodule
module sl(input [95:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module fl(input clk, input signed [31:0] x, y, output logic signed [31:0] q); always_ff @(posedge clk) q <= x / y; endmodule
module t_6(input clk, input signed [31:0] a, output logic signed [31:0] o, p); function automatic signed [31:0] f(input signed [31:0] x, y); return x / y; endfunction wire signed [31:0] m = 32'sh80000000, n = -1; assign o = f(m, n), p = f(a, n); endmodule
