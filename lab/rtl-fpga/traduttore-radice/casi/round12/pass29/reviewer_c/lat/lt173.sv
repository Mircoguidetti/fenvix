module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt173(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 assign z = 0;
 assign e0 = clk;
 wire [8:0] s1; assign s1[8 +: 1] = e1; assign s1[6 +: 2] = l1; assign s1[5 +: 1] = e0; assign s1[4 +: 1] = e2; assign s1[2 +: 2] = l2; assign s1[0 +: 2] = l0;
 always_ff @(negedge clk) q <= q ^ s2 ^ s0;
 always_latch if (e1) l1 <= q[1:0];
 assign e1 = (q[0] & a) & (s2[0 +: 1] != 0);
 always_latch if (e2) l2 = d[1:0];
 logic [8:0] s0; always_comb s0 = {e0,l1,l0,l2,e1,e2};
 always @* if (s1[5]) l0 = q[1:0];
 assign e2 = !clk | g;
 wire [8:0] s2; pass #(9) p2({e2,l2,l0,e1,l1,e0}, s2);
 assign y = {s0,s1,s2};
endmodule
