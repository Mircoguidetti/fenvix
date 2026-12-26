module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt103(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 always_latch if (s2[0]) l1 = d[3:0];
 assign e0 = !clk | g;
 always_latch if (e0) l0 <= (a ^ d[3:0] ^ s0[13]);
 assign e2 = (clk) & (s2[1 +: 4] != 0);
 wire [14:0] s0; assign s0[14 +: 1] = e1; assign s0[13 +: 1] = e0; assign s0[9 +: 4] = l2; assign s0[5 +: 4] = l0; assign s0[1 +: 4] = l1; assign s0[0 +: 1] = e2;
 assign z = 0;
 wire [14:0] s2; pass #(15) p2({l1,l2,e0,e2,l0,e1}, s2);
 always_latch if (e2) l2 <= (a ^ d[3:0] ^ s0[13 +: 1]);
 logic [13:0] s1; always_comb s1 = {e1,e2,l1,l0,l2};
 assign e1 = q[0] & a;
 assign y = {s0,s1,s2};
endmodule
