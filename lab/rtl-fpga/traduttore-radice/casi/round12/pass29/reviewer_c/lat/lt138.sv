module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt138(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 wire [4:0] s0; pass #(5) p0({l0,e0,e1,l1,l2}, s0);
 assign e0 = a;
 wire [5:0] s1 = {l2,l0,e1,e2,e0,l1};
 always_ff @(negedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 always_latch if (e2) l2 <= a ^ d[0:0];
 assign z = 0;
 assign e2 = (!clk | g) & (l0 != 0);
 always_latch if (e1) l1 <= (d[0:0] | s0[4 +: 1]);
 always @* if (s0[3]) l0 = q[0:0];
 assign e1 = a;
 assign y = {s0,s1};
endmodule
