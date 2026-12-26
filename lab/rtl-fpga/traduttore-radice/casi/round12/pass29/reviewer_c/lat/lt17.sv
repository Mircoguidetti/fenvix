module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt17(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 wire [10:0] s1; pass #(11) p1({e2,e1,l2,e0,l1}, s1);
 assign z = 0;
 always_ff @(negedge clk) q <= q ^ s1;
 always_latch if (e1) l1 = (q[3:0] & e0);
 assign e1 = (clk) & (s0[6 +: 1] != 0);
 assign e2 = clk & q[0];
 always_latch if (s0[6]) l0 <= (a ^ d[3:0] ^ s0[6]);
 assign e0 = a;
 wire [10:0] s0; assign s0[7 +: 4] = l0; assign s0[6 +: 1] = e0; assign s0[5 +: 1] = e1; assign s0[1 +: 4] = l1; assign s0[0 +: 1] = e2;
 always @* if (s0[0]) l2 = (q[3:0] | s0[5 +: 1]);
 assign y = {s0,s1};
endmodule
