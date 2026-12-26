module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt157(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always_ff @(negedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 logic [10:0] s0; always_comb s0 = {e0,l2,e2,e1,l0};
 always_latch if (s0[4]) l1 <= (q[3:0] ^ s0[0 +: 4]);
 always_latch if (s0[5]) l2 <= (a ^ d[3:0] ^ e0);
 assign e0 = clk;
 always @* if (s0[10]) l0 = a ^ d[3:0];
 assign z = 0;
 assign e2 = (g) & (l1 != 0);
 assign e1 = (clk & q[0]) & (s0[0 +: 4] != 0);
 assign y = {s0};
endmodule
