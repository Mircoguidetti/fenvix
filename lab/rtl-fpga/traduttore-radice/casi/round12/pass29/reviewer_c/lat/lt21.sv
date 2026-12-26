module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt21(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (e2) l2 = q[0:0];
 wire [5:0] s2; pass #(6) p2({l1,l2,e2,l0,e0,e1}, s2);
 assign e2 = (!clk & a) & (s1[5 +: 1] != 0);
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 always @* if (e1) l1 = (d[0:0] ^ l0);
 wire [5:0] s1; pass #(6) p1({e0,l2,l0,e2,l1,e1}, s1);
 wire [5:0] s0 = {e1,l1,l0,e2,l2,e0};
 assign e0 = q[0] & a;
 always_latch if (e0) l0 = a ^ d[0:0];
 assign z = 0;
 assign e1 = clk;
 assign y = {s0,s1,s2};
endmodule
