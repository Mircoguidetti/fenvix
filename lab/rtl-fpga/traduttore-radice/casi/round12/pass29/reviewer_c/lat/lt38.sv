module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt38(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 assign e1 = (clk & q[0]) & (s1[11 +: 4] != 0);
 always_latch if (e1) l1 = (d[3:0] & s1[11 +: 4]);
 assign z = 0;
 assign e0 = !clk | g;
 assign e2 = a;
 always_latch if (e0) l0 <= (d[3:0] ^ {4{e0}});
 wire [14:0] s1; pass #(15) p1({l0,e0,e2,l2,l1,e1}, s1);
 wire [14:0] s0; assign s0[14 +: 1] = e0; assign s0[10 +: 4] = l2; assign s0[6 +: 4] = l1; assign s0[5 +: 1] = e1; assign s0[1 +: 4] = l0; assign s0[0 +: 1] = e2;
 always @* if (e2) l2 = d[3:0];
 always_ff @(negedge clk) q <= q ^ s0;
 assign y = {s0,s1};
endmodule
