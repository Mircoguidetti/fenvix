module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt97(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 assign e2 = a;
 assign e0 = g;
 always_latch if (e0) l0 = d[0:0];
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 always @* if (s1[0]) l2 = (d[0:0] ^ s0[1]);
 wire [5:0] s1 = {l1,e0,l0,e1,l2,e2};
 wire [4:0] s0; pass #(5) p0({l1,e0,l2,e2,e1}, s0);
 always_latch if (e1) l1 = (a ^ d[0:0] ^ l0);
 assign e1 = (clk & q[0]) & (l0 != 0);
 assign z = 0;
 assign y = {s0,s1};
endmodule
