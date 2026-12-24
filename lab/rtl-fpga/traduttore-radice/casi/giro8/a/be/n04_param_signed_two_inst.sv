module c #(parameter signed [3:0] P = 1)(input [7:0] a, output [7:0] y); assign y = a * P; endmodule
module n04_param_signed_two_inst(input clk, input [7:0] a, output reg [7:0] q); wire [7:0] x, y; c #(-3) u(a, x); c #(5) v(a, y); always @(posedge clk) q <= x ^ y; endmodule
