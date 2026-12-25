module av #(parameter W = 32) (input signed [W-1:0] s, n, output signed [W-1:0] q); wire signed [W-1:0] z = s; assign q = z / n; endmodule
module sl(input [95:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module fl(input clk, input signed [31:0] x, y, output logic signed [31:0] q); always_ff @(posedge clk) q <= x / y; endmodule
module t_3(input clk, input [95:0] a, input [5:0] b, output [7:0] o, p); sl u1(96'hffffffffffffffffffffffff, 7'd90, o); sl u2(a, {1'b0, b}, p); endmodule
