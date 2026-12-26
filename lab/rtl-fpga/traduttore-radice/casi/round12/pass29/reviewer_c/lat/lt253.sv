module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt253(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 assign e0 = clk & g;
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 always @* if (e0) l0 = a ^ d[3:0];
 wire [13:0] s1; pass #(14) p1({e1,e2,l1,l0,l2}, s1);
 assign e2 = (!clk | g) & (s0[5 +: 1] != 0);
 always @* if (e1) l1 = q[3:0];
 assign z = 0;
 assign e1 = (a) & (s0[6 +: 1] != 0);
 wire [10:0] s0; pass #(11) p0({l2,e0,e1,l0,e2}, s0);
 always_latch if (e2) l2 <= (q[3:0] & e0);
 assign y = {s0,s1};
endmodule
