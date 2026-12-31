module sub #(parameter type T = logic, int N = 1)(input clk, input T [N-1:0] a, output T [N-1:0] y); always_ff @(posedge clk) y <= a; endmodule
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
sub #(.T(logic [15:0]), .N(2)) u(clk, a, y);
endmodule
