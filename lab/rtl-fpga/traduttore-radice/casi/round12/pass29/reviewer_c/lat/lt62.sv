module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt62(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_latch if (s0[5]) l0 <= d[3:0];
 assign e1 = !clk;
 assign z = 0;
 always_latch if (e1) l1 <= (d[3:0] & s0[6 +: 4]);
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 assign e0 = a;
 wire [9:0] s0; assign s0[6 +: 4] = l0; assign s0[5 +: 1] = e0; assign s0[4 +: 1] = e1; assign s0[0 +: 4] = l1;
 assign y = {s0};
endmodule
