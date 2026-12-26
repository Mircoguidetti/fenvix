module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt171(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always @* if (s0[5]) l0 = a ^ d[3:0];
 logic [10:0] s1; always_comb s1 = {e0,e1,l0,l1,e2};
 assign e0 = clk & q[0];
 always_ff @(posedge clk) q <= q ^ s1;
 always_latch if (s1[9]) l1 <= (a ^ d[3:0] | e0);
 always_latch if (e2) l2 <= (d[3:0] | s0[5 +: 1]);
 assign e1 = clk;
 logic [14:0] s0; always_comb s0 = {l1,e2,l2,e0,e1,l0};
 assign z = 0;
 assign e2 = a;
 assign y = {s0,s1};
endmodule
