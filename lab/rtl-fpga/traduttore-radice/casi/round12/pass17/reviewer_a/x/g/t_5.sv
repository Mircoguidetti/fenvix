module av #(parameter W = 32) (input signed [W-1:0] s, n, output signed [W-1:0] q); wire signed [W-1:0] z = s; assign q = z / n; endmodule
module sl(input [95:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module fl(input clk, input signed [31:0] x, y, output logic signed [31:0] q); always_ff @(posedge clk) q <= x / y; endmodule
module t_5(input clk, input signed [31:0] a, output logic signed [31:0] o [2]); wire signed [31:0] k [2]; assign k[0] = 32'sh80000000; assign k[1] = a; wire signed [31:0] m = -1; always_ff @(posedge clk) for (int i = 0; i < 2; i++) o[i] <= k[i] / m; endmodule
