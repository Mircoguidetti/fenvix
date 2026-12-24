module c #(parameter type T = logic [3:0])(input clk, input T a, input [7:0] b, output reg [7:0] y, output reg signed [9:0] z); always @(posedge clk) begin y <= a + b; z <= a; end endmodule
module n06_type_param_sign(input clk, input [3:0] a, input [7:0] b, output [7:0] q, r, output signed [9:0] s, t); c u(clk, a, b, q, s); c #(logic signed [3:0]) v(clk, a, b, r, t); endmodule
