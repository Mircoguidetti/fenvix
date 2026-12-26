module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt100(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 wire [5:0] s0; assign s0[5 +: 1] = e1; assign s0[4 +: 1] = l0; assign s0[3 +: 1] = e2; assign s0[2 +: 1] = l2; assign s0[1 +: 1] = e0; assign s0[0 +: 1] = l1;
 always_latch if (s1[3]) l2 <= (q[0:0] | l1);
 logic [5:0] s1; always_comb s1 = {l1,e1,e2,l2,e0,l0};
 assign e0 = a;
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 assign e2 = clk & g;
 always_latch if (s1[4]) l1 = (a ^ d[0:0] ^ l0);
 assign z = 0;
 assign e1 = (clk & q[0]) & (s0[4 +: 1] != 0);
 always @* if (s0[1]) l0 = q[0:0];
 assign y = {s0,s1};
endmodule
