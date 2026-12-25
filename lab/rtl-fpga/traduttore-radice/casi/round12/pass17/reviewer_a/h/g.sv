module av #(parameter W = 32) (input signed [W-1:0] s, n, output signed [W-1:0] q); wire signed [W-1:0] z = s; assign q = z / n; endmodule
module sl(input [95:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module fl(input clk, input signed [31:0] x, y, output logic signed [31:0] q); always_ff @(posedge clk) q <= x / y; endmodule
module t_1(input clk, input signed [31:0] a, b, output signed [31:0] o, p); av u1(32'sh80000000, -1, o); av u2(a, b, p); endmodule
module t_2(input clk, input signed [31:0] a, b, output signed [31:0] o, p); fl u1(clk, 32'sh80000000, -1, o); fl u2(clk, a, b, p); endmodule
module t_3(input clk, input [95:0] a, input [5:0] b, output [7:0] o, p); sl u1(96'hffffffffffffffffffffffff, 7'd90, o); sl u2(a, {1'b0, b}, p); endmodule
module t_4(input clk, input signed [31:0] a, output logic signed [31:0] o, p); wire signed [31:0] k [2]; assign k[0] = 32'sh80000000; assign k[1] = a; always_ff @(posedge clk) begin o <= k[0] / -1; p <= k[1] / -1; end endmodule
module t_5(input clk, input signed [31:0] a, output logic signed [31:0] o [2]); wire signed [31:0] k [2]; assign k[0] = 32'sh80000000; assign k[1] = a; wire signed [31:0] m = -1; always_ff @(posedge clk) for (int i = 0; i < 2; i++) o[i] <= k[i] / m; endmodule
module t_6(input clk, input signed [31:0] a, output logic signed [31:0] o, p); function automatic signed [31:0] f(input signed [31:0] x, y); return x / y; endfunction wire signed [31:0] m = 32'sh80000000, n = -1; assign o = f(m, n), p = f(a, n); endmodule
module t_7(input clk, input [95:0] a, output logic [7:0] o, p); function automatic [7:0] f(input [95:0] x, input [6:0] y); return x[y +: 8]; endfunction wire [95:0] m = '1; wire [6:0] n = 90; assign o = f(m, n), p = f(a, {2'b0, a[4:0]}); endmodule
module t_8(input clk, input [95:0] a, output logic [7:0] o [2]); wire [95:0] m = '1; for (genvar i = 0; i < 2; i++) begin : g wire [6:0] n; if (i == 0) assign n = 90; else assign n = {2'b0, a[4:0]}; assign o[i] = m[n +: 8]; end endmodule
module t_9(input clk, input signed [31:0] a, output signed [31:0] o); wire signed [31:0] m = 32'sh80000000, n = -1; assign o = a[0] ? m / n : a / n; endmodule
