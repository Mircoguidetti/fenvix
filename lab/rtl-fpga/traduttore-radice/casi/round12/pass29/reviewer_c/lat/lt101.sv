module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt101(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 assign e1 = (!clk | g) & (s1[4 +: 1] != 0);
 always @* if (s0[0]) l0 = q[3:0];
 assign z = 0;
 assign e0 = !clk & a;
 wire [9:0] s1 = {e1,l0,e0,l1};
 wire [9:0] s0; pass #(10) p0({e1,l0,l1,e0}, s0);
 always_ff @(posedge clk) q <= q ^ s1 ^ s0;
 wire [9:0] s2; assign s2[6 +: 4] = l1; assign s2[2 +: 4] = l0; assign s2[1 +: 1] = e0; assign s2[0 +: 1] = e1;
 always_latch if (e1) l1 = (a ^ d[3:0] & s0[0 +: 1]);
 assign y = {s0,s1,s2};
endmodule
