module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt251(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 assign z = 0;
 always_latch if (s2[4]) l0 <= d[1:0];
 assign e1 = a;
 always_ff @(posedge clk) q <= q ^ s1 ^ s0;
 always_latch if (s1[5]) l1 <= (a ^ d[1:0] & l0);
 logic [8:0] s0; always_comb s0 = {l2,l1,l0,e0,e2,e1};
 wire [6:0] s1 = {e2,e1,e0,l1,l2};
 always_latch if (e2) l2 = (d[1:0] ^ {2{e2}});
 assign e0 = q[0] & a;
 assign e2 = clk & g;
 logic [8:0] s2; always_comb s2 = {l2,l0,e0,l1,e2,e1};
 assign y = {s0,s1,s2};
endmodule
