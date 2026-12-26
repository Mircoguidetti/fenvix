module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt79(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 assign e2 = (clk & g) & (s0[2 +: 1] != 0);
 assign e1 = q[0] & a;
 always_latch if (e1) l1 <= (q[0:0] ^ s0[2 +: 1]);
 always_ff @(negedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 assign z = 0;
 wire [5:0] s1; pass #(6) p1({e2,e0,e1,l1,l0,l2}, s1);
 logic [4:0] s0; always_comb s0 = {l2,e0,l0,e2,l1};
 always @* if (e0) l0 = q[0:0];
 always_latch if (s1[5]) l2 <= a ^ d[0:0];
 assign e0 = q[0] & a;
 assign y = {s0,s1};
endmodule
