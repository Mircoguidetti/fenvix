module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt53(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 assign e1 = !clk | g;
 assign z = 0;
 logic [9:0] s1; always_comb s1 = {l1,e0,e1,l0};
 assign e0 = clk & g;
 always_latch if (s0[0]) l1 = (d[3:0] | e0);
 always_latch if (s0[1]) l0 <= a ^ d[3:0];
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 wire [9:0] s0; assign s0[6 +: 4] = l0; assign s0[2 +: 4] = l1; assign s0[1 +: 1] = e0; assign s0[0 +: 1] = e1;
 assign y = {s0,s1};
endmodule
