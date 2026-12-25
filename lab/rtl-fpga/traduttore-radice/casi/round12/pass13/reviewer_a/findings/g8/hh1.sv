module hh1_a(input clk, input [7:0] d, input rst, output logic [7:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= 8'h80; else q <= q + d; endmodule
module hh1(input clk, input [7:0] a, output [7:0] y, z); wire [7:0] t; hh1_a #() u(clk, a, 1'b0, y); hh1_a v(clk, a, y[7] & 1'b0, z); endmodule
