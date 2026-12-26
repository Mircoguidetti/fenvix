module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt216(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 assign e0 = !clk;
 always_ff @(posedge e0) z <= z + 1;
 always @* if (e1) l1 = (a ^ d[0:0] & s1[2 +: 1]);
 assign e1 = !clk | g;
 logic [3:0] s2; always_comb s2 = {e0,l1,l0,e1};
 wire [3:0] s0; assign s0[3 +: 1] = e0; assign s0[2 +: 1] = l0; assign s0[1 +: 1] = l1; assign s0[0 +: 1] = e1;
 wire [3:0] s1; pass #(4) p1({e1,e0,l1,l0}, s1);
 always_ff @(negedge clk) q <= q ^ s2;
 always_latch if (e0) l0 <= a ^ d[0:0];
 assign y = {s0,s1,s2};
endmodule
