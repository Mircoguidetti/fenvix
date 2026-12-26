module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt195(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (e1) l1 <= (a ^ d[3:0] ^ s0[6 +: 1]);
 logic [14:0] s0; always_comb s0 = {l2,l0,e0,e1,l1,e2};
 always_ff @(posedge e0) z <= z + 1;
 assign e1 = !clk & a;
 always_ff @(negedge clk) q <= q ^ s0;
 always_latch if (s0[0]) l2 = (a ^ d[3:0] & s0[6 +: 1]);
 always_latch if (s0[6]) l0 = a ^ d[3:0];
 assign e2 = clk & g;
 assign e0 = g;
 assign y = {s0};
endmodule
