module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt163(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (e0) l0 <= q[3:0];
 always @* if (e1) l1 = a ^ d[3:0];
 always_ff @(negedge clk) q <= q ^ s2;
 always_ff @(posedge e0) z <= z + 1;
 wire [14:0] s1; assign s1[14 +: 1] = e0; assign s1[10 +: 4] = l0; assign s1[6 +: 4] = l2; assign s1[5 +: 1] = e1; assign s1[4 +: 1] = e2; assign s1[0 +: 4] = l1;
 assign e0 = a;
 assign e2 = a;
 always_latch if (e2) l2 = (a ^ d[3:0] & s1[0 +: 4]);
 assign e1 = (!clk & a) & (s2[13 +: 1] != 0);
 wire [14:0] s2; pass #(15) p2({e1,e0,e2,l0,l1,l2}, s2);
 wire [10:0] s0 = {e1,e2,l0,l2,e0};
 assign y = {s0,s1,s2};
endmodule
