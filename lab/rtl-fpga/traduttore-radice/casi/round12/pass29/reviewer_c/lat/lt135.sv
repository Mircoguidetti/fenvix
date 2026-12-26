module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt135(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 wire [9:0] s2; assign s2[6 +: 4] = l0; assign s2[5 +: 1] = e0; assign s2[4 +: 1] = e1; assign s2[0 +: 4] = l1;
 always_latch if (s1[4]) l0 <= a ^ d[3:0];
 assign z = 0;
 wire [5:0] s1; assign s1[5 +: 1] = e1; assign s1[4 +: 1] = e0; assign s1[0 +: 4] = l1;
 assign e1 = (g) & (s2[6 +: 4] != 0);
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 assign e0 = clk & g;
 wire [9:0] s0; assign s0[6 +: 4] = l0; assign s0[5 +: 1] = e1; assign s0[1 +: 4] = l1; assign s0[0 +: 1] = e0;
 always_latch if (e1) l1 = (a ^ d[3:0] | e0);
 assign y = {s0,s1,s2};
endmodule
