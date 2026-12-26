module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt130(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 wire [14:0] s1; assign s1[14 +: 1] = e1; assign s1[10 +: 4] = l0; assign s1[9 +: 1] = e0; assign s1[8 +: 1] = e2; assign s1[4 +: 4] = l1; assign s1[0 +: 4] = l2;
 always_latch if (s1[8]) l2 = q[3:0];
 assign e0 = !clk;
 logic [13:0] s0; always_comb s0 = {l2,l1,l0,e1,e0};
 assign e1 = (!clk | g) & (s0[2 +: 4] != 0);
 always_ff @(posedge clk) q <= q ^ s1 ^ s0;
 always @* if (s1[9]) l0 = q[3:0];
 always @* if (s1[14]) l1 = (q[3:0] & s0[0 +: 1]);
 assign e2 = clk & q[0];
 always_ff @(posedge e0) z <= z + 1;
 assign y = {s0,s1};
endmodule
