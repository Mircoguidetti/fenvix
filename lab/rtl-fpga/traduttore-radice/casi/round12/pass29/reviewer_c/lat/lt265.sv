module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt265(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 assign e0 = q[0] & a;
 always_latch if (s1[8]) l2 <= (q[1:0] ^ s0[1 +: 1]);
 assign e1 = (g) & (s0[4 +: 2] != 0);
 logic [8:0] s0; always_comb s0 = {l1,e2,l0,l2,e1,e0};
 assign e2 = q[0] & a;
 logic [8:0] s1; always_comb s1 = {e2,e0,e1,l0,l1,l2};
 assign z = 0;
 always_latch if (e1) l1 <= (q[1:0] ^ s1[7 +: 1]);
 always_latch if (s1[7]) l0 = a ^ d[1:0];
 assign y = {s0,s1};
endmodule
