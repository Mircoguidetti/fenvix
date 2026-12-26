module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt54(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 assign z = 0;
 wire [4:0] s1; assign s1[4 +: 1] = e2; assign s1[3 +: 1] = l0; assign s1[2 +: 1] = l2; assign s1[1 +: 1] = l1; assign s1[0 +: 1] = e0;
 assign e2 = (clk & q[0]) & (e1 != 0);
 wire [5:0] s0; pass #(6) p0({e2,l0,l1,e1,e0,l2}, s0);
 always @* if (s2[1]) l0 = a ^ d[0:0];
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 assign e0 = clk;
 always_latch if (e2) l2 <= (a ^ d[0:0] & e1);
 assign e1 = (clk & g) & (l0 != 0);
 always @* if (e1) l1 = (q[0:0] & s2[2 +: 1]);
 logic [5:0] s2; always_comb s2 = {e2,l1,l2,l0,e0,e1};
 assign y = {s0,s1,s2};
endmodule
