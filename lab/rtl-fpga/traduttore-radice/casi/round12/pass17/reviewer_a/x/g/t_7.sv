module av #(parameter W = 32) (input signed [W-1:0] s, n, output signed [W-1:0] q); wire signed [W-1:0] z = s; assign q = z / n; endmodule
module sl(input [95:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module fl(input clk, input signed [31:0] x, y, output logic signed [31:0] q); always_ff @(posedge clk) q <= x / y; endmodule
module t_7(input clk, input [95:0] a, output logic [7:0] o, p); function automatic [7:0] f(input [95:0] x, input [6:0] y); return x[y +: 8]; endfunction wire [95:0] m = '1; wire [6:0] n = 90; assign o = f(m, n), p = f(a, {2'b0, a[4:0]}); endmodule
