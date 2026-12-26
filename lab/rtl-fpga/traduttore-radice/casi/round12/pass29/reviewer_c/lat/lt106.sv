module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt106(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (e0) l0 = a ^ d[3:0];
 always_latch if (s0[1]) l2 <= (q[3:0] | e1);
 always_ff @(negedge clk) q <= q ^ s0;
 assign e1 = (a) & (s0[2 +: 1] != 0);
 always_latch if (e1) l1 = (d[3:0] ^ s0[3 +: 4]);
 logic [14:0] s0; always_comb s0 = {l2,l1,l0,e0,e2,e1};
 always_ff @(posedge e0) z <= z + 1;
 assign e0 = q[0] & a;
 assign e2 = a;
 assign y = {s0};
endmodule
