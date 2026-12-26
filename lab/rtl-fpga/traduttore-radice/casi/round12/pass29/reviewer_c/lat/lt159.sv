module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt159(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 wire [5:0] s0; pass #(6) p0({l1,e0,l0,e1}, s0);
 always_latch if (s1[2]) l0 = a ^ d[1:0];
 assign e1 = (a) & (s0[1 +: 2] != 0);
 always_ff @(posedge e0) z <= z + 1;
 wire [3:0] s2; assign s2[3 +: 1] = e1; assign s2[2 +: 1] = e0; assign s2[0 +: 2] = l1;
 assign e0 = clk & g;
 always_latch if (e1) l1 = (q[1:0] ^ s1[0 +: 2]);
 always_ff @(negedge clk) q <= q ^ {l0,l1,e0,e1};
 wire [5:0] s1; assign s1[5 +: 1] = e1; assign s1[3 +: 2] = l1; assign s1[2 +: 1] = e0; assign s1[0 +: 2] = l0;
 assign y = {s0,s1,s2};
endmodule
