module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt156(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (s1[2]) l1 = (d[1:0] & s0[8 +: 1]);
 assign e1 = (!clk) & (l0 != 0);
 wire [8:0] s0; pass #(9) p0({e0,e1,l0,e2,l2,l1}, s0);
 assign e0 = g;
 always_latch if (e2) l2 = (q[1:0] | e0);
 always @* if (s0[8]) l0 = d[1:0];
 assign z = 0;
 wire [8:0] s2 = {l2,e0,e2,e1,l1,l0};
 always_ff @(posedge clk) q <= q ^ s2 ^ s0;
 assign e2 = (g) & (s2[2 +: 2] != 0);
 wire [8:0] s1; pass #(9) p1({l0,l2,e2,e0,e1,l1}, s1);
 assign y = {s0,s1,s2};
endmodule
