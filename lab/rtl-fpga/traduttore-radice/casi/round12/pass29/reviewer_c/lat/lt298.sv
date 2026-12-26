module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt298(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 wire [3:0] s2; assign s2[3 +: 1] = l1; assign s2[2 +: 1] = e0; assign s2[1 +: 1] = l0; assign s2[0 +: 1] = e1;
 assign e1 = (!clk & a) & (s1[0 +: 1] != 0);
 wire [2:0] s1; pass #(3) p1({l1,l0,e0}, s1);
 always_latch if (e0) l0 <= q[0:0];
 assign e0 = !clk;
 always_latch if (s0[1]) l1 = (a ^ d[0:0] ^ {1{e1}});
 assign z = 0;
 wire [3:0] s0; pass #(4) p0({l0,e0,e1,l1}, s0);
 always_ff @(negedge clk) q <= q ^ s1;
 assign y = {s0,s1,s2};
endmodule
