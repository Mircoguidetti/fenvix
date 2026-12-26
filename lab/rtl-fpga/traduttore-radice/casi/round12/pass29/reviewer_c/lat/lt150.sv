module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt150(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always_latch if (s0[8]) l2 = (q[1:0] ^ s0[8]);
 assign e2 = (a) & (e1 != 0);
 assign e1 = (q[0] & a) & (s0[4 +: 1] != 0);
 always @* if (s0[7]) l1 = a ^ d[1:0];
 assign z = 0;
 assign e0 = g;
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 wire [8:0] s0; assign s0[8 +: 1] = e2; assign s0[7 +: 1] = e1; assign s0[5 +: 2] = l0; assign s0[4 +: 1] = e0; assign s0[2 +: 2] = l2; assign s0[0 +: 2] = l1;
 always_latch if (e0) l0 = q[1:0];
 assign y = {s0};
endmodule
