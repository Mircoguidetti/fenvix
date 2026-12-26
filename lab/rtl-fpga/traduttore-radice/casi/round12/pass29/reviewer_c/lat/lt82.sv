module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt82(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 wire [5:0] s2 = {l2,e0,e2,l0,l1,e1};
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 assign e0 = q[0] & a;
 wire [4:0] s0; assign s0[4 +: 1] = l0; assign s0[3 +: 1] = e0; assign s0[2 +: 1] = e2; assign s0[1 +: 1] = e1; assign s0[0 +: 1] = l1;
 always @* if (e0) l0 = (q[0:0] ^ {1{e0}});
 wire [4:0] s1; pass #(5) p1({l1,e2,l2,e1,e0}, s1);
 always_latch if (e1) l1 <= q[0:0];
 assign e1 = (!clk | g) & (s0[3 +: 1] != 0);
 assign e2 = !clk | g;
 always @* if (e2) l2 = (a ^ d[0:0] & s0[0 +: 1]);
 assign z = 0;
 assign y = {s0,s1,s2};
endmodule
