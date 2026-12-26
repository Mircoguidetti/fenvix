module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt70(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 wire [3:0] s2; assign s2[3 +: 1] = e0; assign s2[2 +: 1] = l0; assign s2[1 +: 1] = l1; assign s2[0 +: 1] = e1;
 assign z = 0;
 assign e0 = !clk | g;
 always_ff @(posedge clk) q <= q ^ s2 ^ s0;
 wire [3:0] s1; assign s1[3 +: 1] = l1; assign s1[2 +: 1] = e0; assign s1[1 +: 1] = e1; assign s1[0 +: 1] = l0;
 wire [3:0] s0 = {e0,l0,l1,e1};
 always_latch if (e1) l1 <= (a ^ d[0:0] ^ e0);
 assign e1 = (clk) & (s0[2 +: 1] != 0);
 always_latch if (e0) l0 <= d[0:0];
 assign y = {s0,s1,s2};
endmodule
