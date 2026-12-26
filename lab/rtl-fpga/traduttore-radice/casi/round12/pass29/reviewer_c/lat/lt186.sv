module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt186(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 assign e0 = clk;
 always @* if (e1) l1 = (a ^ d[1:0] ^ s2[0 +: 1]);
 always_latch if (s2[0]) l0 = d[1:0];
 assign e2 = (!clk & a) & (s0[7 +: 2] != 0);
 always_latch if (s2[1]) l2 = q[1:0];
 wire [8:0] s0; assign s0[7 +: 2] = l1; assign s0[6 +: 1] = e1; assign s0[4 +: 2] = l2; assign s0[3 +: 1] = e2; assign s0[1 +: 2] = l0; assign s0[0 +: 1] = e0;
 assign e1 = clk & q[0];
 wire [6:0] s1 = {e0,e1,e2,l0,l2};
 always_ff @(negedge clk) q <= q ^ s2;
 assign z = 0;
 wire [8:0] s2; assign s2[7 +: 2] = l1; assign s2[5 +: 2] = l2; assign s2[3 +: 2] = l0; assign s2[2 +: 1] = e1; assign s2[1 +: 1] = e2; assign s2[0 +: 1] = e0;
 assign y = {s0,s1,s2};
endmodule
