module s(input ck, input en, input [3:0] d, output logic [3:0] q); always_ff @(posedge ck iff en) q <= d; endmodule
module top(input clk, input clk2, input [3:0] a, output [3:0] y, output [3:0] z);
 s u(clk, clk2, a, y); s v(clk2, clk, y, z);
endmodule
