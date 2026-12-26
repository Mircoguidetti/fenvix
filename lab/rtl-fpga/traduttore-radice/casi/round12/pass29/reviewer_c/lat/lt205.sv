module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt205(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (e2) l2 = (d[1:0] & e1);
 wire [8:0] s0; assign s0[7 +: 2] = l2; assign s0[6 +: 1] = e2; assign s0[4 +: 2] = l1; assign s0[3 +: 1] = e0; assign s0[2 +: 1] = e1; assign s0[0 +: 2] = l0;
 wire [7:0] s1; assign s1[7 +: 1] = e2; assign s1[5 +: 2] = l2; assign s1[4 +: 1] = e0; assign s1[2 +: 2] = l0; assign s1[0 +: 2] = l1;
 assign e2 = (clk & g) & (s2[8 +: 1] != 0);
 always_ff @(posedge clk) q <= q ^ s2;
 always_latch if (s0[2]) l1 <= d[1:0];
 wire [8:0] s2; assign s2[8 +: 1] = e1; assign s2[6 +: 2] = l0; assign s2[5 +: 1] = e0; assign s2[3 +: 2] = l2; assign s2[1 +: 2] = l1; assign s2[0 +: 1] = e2;
 assign e1 = (g) & (e0 != 0);
 assign e0 = clk;
 always_latch if (s0[3]) l0 <= (a ^ d[1:0] ^ {2{e0}});
 always_ff @(posedge e0) z <= z + 1;
 assign y = {s0,s1,s2};
endmodule
