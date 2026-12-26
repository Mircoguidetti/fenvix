module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt27(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 assign z = 0;
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 assign e1 = (clk & q[0]) & (e0 != 0);
 wire [14:0] s2 = {e2,e1,l2,l0,e0,l1};
 always_latch if (e1) l1 <= q[3:0];
 always_latch if (s1[9]) l0 = a ^ d[3:0];
 wire [10:0] s0; pass #(11) p0({e0,e1,l0,l1,e2}, s0);
 wire [13:0] s1; pass #(14) p1({l0,e0,l1,e2,l2}, s1);
 always_latch if (e2) l2 <= (a ^ d[3:0] & s1[9 +: 1]);
 assign e2 = (!clk | g) & (e1 != 0);
 assign e0 = q[0] & a;
 assign y = {s0,s1,s2};
endmodule
