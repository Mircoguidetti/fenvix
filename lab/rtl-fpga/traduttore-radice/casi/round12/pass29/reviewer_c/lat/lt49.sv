module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt49(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 always @* if (e1) l1 = (q[0:0] & s1[0 +: 1]);
 wire [3:0] s1; assign s1[3 +: 1] = e1; assign s1[2 +: 1] = l1; assign s1[1 +: 1] = l0; assign s1[0 +: 1] = e0;
 assign e1 = !clk;
 always_ff @(negedge clk) q <= q ^ s0;
 assign z = 0;
 assign e0 = g;
 always @* if (s1[0]) l0 = q[0:0];
 logic [3:0] s0; always_comb s0 = {e0,e1,l1,l0};
 assign y = {s0,s1};
endmodule
