module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt211(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_latch if (e0) l0 = d[3:0];
 always_latch if (s1[1]) l1 <= (q[3:0] & s2[1 +: 1]);
 wire [9:0] s1; assign s1[6 +: 4] = l1; assign s1[2 +: 4] = l0; assign s1[1 +: 1] = e1; assign s1[0 +: 1] = e0;
 assign e1 = (clk) & (s0[9 +: 1] != 0);
 always_ff @(negedge clk) q <= q ^ s2 ^ s0;
 logic [9:0] s0; always_comb s0 = {e0,e1,l0,l1};
 logic [9:0] s2; always_comb s2 = {l1,l0,e0,e1};
 always_ff @(posedge e0) z <= z + 1;
 assign e0 = q[0] & a;
 assign y = {s0,s1,s2};
endmodule
