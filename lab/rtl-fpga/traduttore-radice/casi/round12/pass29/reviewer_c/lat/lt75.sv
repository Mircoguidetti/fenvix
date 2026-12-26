module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt75(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 wire [8:0] s1; pass #(9) p1({e0,e1,l1,l0,l2,e2}, s1);
 assign z = 0;
 assign e2 = (!clk & a) & (l0 != 0);
 assign e0 = clk & g;
 wire [6:0] s0; assign s0[6 +: 1] = e2; assign s0[4 +: 2] = l1; assign s0[2 +: 2] = l2; assign s0[1 +: 1] = e0; assign s0[0 +: 1] = e1;
 assign e1 = q[0] & a;
 always @* if (s1[8]) l0 = q[1:0];
 always_ff @(negedge clk) q <= q ^ s1;
 always_latch if (e1) l1 = (d[1:0] | l0);
 always @* if (s1[0]) l2 = (q[1:0] & e1);
 assign y = {s0,s1};
endmodule
