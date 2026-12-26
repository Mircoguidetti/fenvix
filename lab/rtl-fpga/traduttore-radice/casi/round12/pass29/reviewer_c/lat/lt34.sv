module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt34(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 assign z = 0;
 always_latch if (e0) l0 = q[3:0];
 wire [9:0] s0; assign s0[6 +: 4] = l1; assign s0[5 +: 1] = e0; assign s0[4 +: 1] = e1; assign s0[0 +: 4] = l0;
 always_latch if (e1) l1 = a ^ d[3:0];
 logic [8:0] s2; always_comb s2 = {l1,e1,l0};
 assign e0 = clk & q[0];
 wire [9:0] s1 = {e1,l1,l0,e0};
 assign e1 = (clk & g) & (s0[0 +: 4] != 0);
 always_ff @(posedge clk) q <= q ^ s2 ^ s0;
 assign y = {s0,s1,s2};
endmodule
