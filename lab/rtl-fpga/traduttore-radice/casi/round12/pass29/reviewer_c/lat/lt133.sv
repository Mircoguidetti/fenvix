module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt133(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always_latch if (s1[3]) l1 <= (q[1:0] & s1[0 +: 2]);
 wire [5:0] s0; assign s0[4 +: 2] = l0; assign s0[2 +: 2] = l1; assign s0[1 +: 1] = e1; assign s0[0 +: 1] = e0;
 wire [5:0] s1; assign s1[4 +: 2] = l1; assign s1[3 +: 1] = e1; assign s1[2 +: 1] = e0; assign s1[0 +: 2] = l0;
 assign e1 = (a) & (s1[0 +: 2] != 0);
 always_ff @(posedge e0) z <= z + 1;
 assign e0 = !clk & a;
 always_latch if (e0) l0 <= q[1:0];
 always_ff @(posedge clk) q <= q ^ {l0,l1,e0,e1};
 assign y = {s0,s1};
endmodule
