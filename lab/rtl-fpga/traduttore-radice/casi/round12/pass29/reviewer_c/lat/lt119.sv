module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt119(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always_latch if (e0) l0 = (d[1:0] ^ {2{e0}});
 assign e0 = !clk;
 wire [5:0] s1; assign s1[5 +: 1] = e0; assign s1[4 +: 1] = e1; assign s1[2 +: 2] = l0; assign s1[0 +: 2] = l1;
 assign e1 = (!clk) & (s1[5 +: 1] != 0);
 wire [5:0] s2; pass #(6) p2({e1,l1,l0,e0}, s2);
 always_ff @(posedge e0) z <= z + 1;
 wire [5:0] s0; pass #(6) p0({l1,e0,l0,e1}, s0);
 always @* if (e1) l1 = (d[1:0] & s1[5 +: 1]);
 always_ff @(posedge clk) q <= q ^ s2 ^ s0;
 assign y = {s0,s1,s2};
endmodule
