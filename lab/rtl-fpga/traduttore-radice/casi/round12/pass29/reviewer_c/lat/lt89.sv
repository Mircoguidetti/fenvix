module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt89(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 wire [3:0] s0; assign s0[3 +: 1] = l1; assign s0[2 +: 1] = e1; assign s0[1 +: 1] = l0; assign s0[0 +: 1] = e0;
 assign e1 = (clk & q[0]) & (s0[1 +: 1] != 0);
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 assign e0 = !clk & a;
 always_latch if (e0) l0 = (q[0:0] ^ s0[0]);
 assign z = 0;
 always_latch if (e1) l1 <= (q[0:0] | s0[0 +: 1]);
 assign y = {s0};
endmodule
