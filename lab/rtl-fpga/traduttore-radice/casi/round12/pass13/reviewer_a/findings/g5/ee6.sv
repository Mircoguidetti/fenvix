module ee6_s(input clk, input on, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
module ee6(input clk, input [7:0] a, output [7:0] y, z, output logic [7:0] k); ee6_s u(clk, 1'b1, a, y); ee6_s v(clk, a[0], a, z); always_ff @(posedge clk) k <= y + z; endmodule
