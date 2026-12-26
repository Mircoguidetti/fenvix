module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt80(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 logic [8:0] s0; always_comb s0 = {l0,e1,l1,l2,e0,e2};
 always_ff @(posedge clk) q <= q ^ s1 ^ s0;
 assign e1 = (clk & g) & (s1[6 +: 2] != 0);
 wire [8:0] s2; assign s2[7 +: 2] = l2; assign s2[6 +: 1] = e2; assign s2[5 +: 1] = e0; assign s2[3 +: 2] = l0; assign s2[2 +: 1] = e1; assign s2[0 +: 2] = l1;
 always_latch if (s0[6]) l1 = (q[1:0] | s0[1 +: 1]);
 logic [8:0] s1; always_comb s1 = {e2,l0,l2,l1,e0,e1};
 always_latch if (s2[5]) l0 <= (a ^ d[1:0] ^ {2{e0}});
 assign e0 = g;
 assign e2 = (a) & (s1[0 +: 1] != 0);
 always_ff @(posedge e0) z <= z + 1;
 always @* if (e2) l2 = d[1:0];
 assign y = {s0,s1,s2};
endmodule
