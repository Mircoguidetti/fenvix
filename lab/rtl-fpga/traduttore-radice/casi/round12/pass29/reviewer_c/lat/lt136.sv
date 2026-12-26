module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt136(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 wire [14:0] s2 = {e2,e0,l2,e1,l1,l0};
 assign e2 = !clk | g;
 assign e1 = (clk & g) & (s2[13 +: 1] != 0);
 always_latch if (e1) l1 = (a ^ d[3:0] | s2[0 +: 4]);
 assign z = 0;
 wire [14:0] s0; pass #(15) p0({l2,l1,e2,e1,e0,l0}, s0);
 assign e0 = clk;
 always @* if (e2) l2 = (d[3:0] & s0[7 +: 4]);
 wire [14:0] s1; pass #(15) p1({e2,l2,e1,l0,e0,l1}, s1);
 always_latch if (s2[13]) l0 = d[3:0];
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 assign y = {s0,s1,s2};
endmodule
