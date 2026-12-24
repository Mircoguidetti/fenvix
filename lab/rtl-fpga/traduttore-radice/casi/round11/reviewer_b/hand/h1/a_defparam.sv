//C clk=2
module sub #(parameter W = 4, parameter [W-1:0] R = 3)(input clk, input [W-1:0] d, output reg [W-1:0] q); initial q = R; always @(posedge clk) q <= d ^ R; endmodule
module a_defparam(input clk, input [7:0] d, output [7:0] q, output [3:0] r); defparam u.W = 8; defparam u.R = 8'h5a; sub u(clk, d, q); sub u2(clk, d[3:0], r); endmodule
