module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_gen(input clk, input signed [31:0] a, output signed [31:0] o [2]); wire signed [31:0] n = -1; for (genvar i = 0; i < 2; i++) begin : g wire signed [31:0] m; if (i == 0) assign m = 32'sh80000000; else assign m = a; assign o[i] = m / n; end endmodule
