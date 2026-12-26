module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt45(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (s1[2]) l2 = (q[1:0] & s0[6 +: 1]);
 assign z = 0;
 always_ff @(posedge clk) q <= q ^ s1;
 assign e2 = (g) & (l0 != 0);
 always_latch if (e0) l0 <= a ^ d[1:0];
 assign e0 = a;
 assign e1 = !clk;
 always_latch if (s0[5]) l1 = q[1:0];
 wire [6:0] s0 = {e0,e1,l1,e2,l0};
 wire [8:0] s1 = {e0,l1,e1,l2,e2,l0};
 assign y = {s0,s1};
endmodule
