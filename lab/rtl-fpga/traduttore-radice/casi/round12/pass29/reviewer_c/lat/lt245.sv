module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt245(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 assign e0 = clk & g;
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 logic [3:0] s0; always_comb s0 = {e1,e0,l1,l0};
 assign z = 0;
 always_latch if (s0[3]) l1 <= a ^ d[0:0];
 assign e1 = (q[0] & a) & (s0[0 +: 1] != 0);
 always_latch if (e0) l0 = (a ^ d[0:0] ^ {1{e0}});
 wire [3:0] s1; pass #(4) p1({l1,e0,l0,e1}, s1);
 assign y = {s0,s1};
endmodule
