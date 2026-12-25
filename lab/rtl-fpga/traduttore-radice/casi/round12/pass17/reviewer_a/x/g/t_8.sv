module av #(parameter W = 32) (input signed [W-1:0] s, n, output signed [W-1:0] q); wire signed [W-1:0] z = s; assign q = z / n; endmodule
module sl(input [95:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module fl(input clk, input signed [31:0] x, y, output logic signed [31:0] q); always_ff @(posedge clk) q <= x / y; endmodule
module t_8(input clk, input [95:0] a, output logic [7:0] o [2]); wire [95:0] m = '1; for (genvar i = 0; i < 2; i++) begin : g wire [6:0] n; if (i == 0) assign n = 90; else assign n = {2'b0, a[4:0]}; assign o[i] = m[n +: 8]; end endmodule
