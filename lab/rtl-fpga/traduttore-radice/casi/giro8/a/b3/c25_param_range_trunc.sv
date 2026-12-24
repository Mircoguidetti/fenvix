module c #(parameter [3:0] P = 9, parameter signed [3:0] S = 7)(input [7:0] a, output [15:0] y); assign y = a + P + S; endmodule
module c25_param_range_trunc(input clk, input [7:0] a, output reg [15:0] q); wire [15:0] n, m; c #(.P(200), .S(12)) u(a, n); c #(-1, -1) v(a, m); always @(posedge clk) q <= n ^ (m << 1);
endmodule
