module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt24(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 always_latch if (s0[4]) l2 <= (q[3:0] ^ l1);
 wire [14:0] s2; pass #(15) p2({l1,e0,l2,e1,l0,e2}, s2);
 always_latch if (e0) l0 = (a ^ d[3:0] ^ {4{e0}});
 always_latch if (e1) l1 <= (q[3:0] | s2[10 +: 1]);
 assign e0 = clk;
 assign e2 = !clk & a;
 assign e1 = (g) & (s0[14 +: 1] != 0);
 assign z = 0;
 wire [14:0] s0; pass #(15) p0({e0,l2,l0,e1,e2,l1}, s0);
 wire [14:0] s1; assign s1[14 +: 1] = e1; assign s1[13 +: 1] = e2; assign s1[12 +: 1] = e0; assign s1[8 +: 4] = l2; assign s1[4 +: 4] = l1; assign s1[0 +: 4] = l0;
 assign y = {s0,s1,s2};
endmodule
