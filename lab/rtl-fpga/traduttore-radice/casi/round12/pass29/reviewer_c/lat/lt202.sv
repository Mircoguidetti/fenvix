module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt202(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 logic [8:0] s0; always_comb s0 = {l2,e1,l0,e0,e2,l1};
 assign e2 = g;
 always_latch if (e2) l2 = (q[1:0] | s1[5 +: 1]);
 always @* if (s1[0]) l0 = a ^ d[1:0];
 assign e0 = g;
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 assign z = 0;
 assign e1 = (q[0] & a) & (s0[4 +: 2] != 0);
 wire [8:0] s1; pass #(9) p1({l1,e2,e1,l2,l0,e0}, s1);
 always_latch if (s1[5]) l1 = (d[1:0] ^ {2{e1}});
 assign y = {s0,s1};
endmodule
