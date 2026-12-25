module a4s(input clk, input rst, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a; real r; always @(posedge clk) r = r + 1.0; string s; initial s = "abc"; always @(posedge clk) if (0) $display("%s", s); endmodule
module a4(input clk, input [3:0] a, output [3:0] q); a4s u(clk, 1'b0, a, q); endmodule
