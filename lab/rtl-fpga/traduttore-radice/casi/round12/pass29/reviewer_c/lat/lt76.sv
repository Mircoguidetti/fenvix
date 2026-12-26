module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt76(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 assign e1 = clk & q[0];
 always_ff @(posedge e0) z <= z + 1;
 always @* if (s0[5]) l0 = a ^ d[1:0];
 always_latch if (e2) l2 = (d[1:0] | s0[2 +: 2]);
 assign e2 = (q[0] & a) & (s1[0 +: 1] != 0);
 always_latch if (e1) l1 <= (a ^ d[1:0] & e0);
 assign e0 = clk & q[0];
 logic [6:0] s0; always_comb s0 = {e1,e0,e2,l0,l2};
 wire [8:0] s1; assign s1[7 +: 2] = l2; assign s1[6 +: 1] = e1; assign s1[4 +: 2] = l0; assign s1[2 +: 2] = l1; assign s1[1 +: 1] = e2; assign s1[0 +: 1] = e0;
 always_ff @(negedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 assign y = {s0,s1};
endmodule
