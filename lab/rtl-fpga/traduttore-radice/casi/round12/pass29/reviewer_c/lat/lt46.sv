module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt46(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1,l2; wire e0,e1,e2;
 always @* if (e2) l2 = (a ^ d[0:0] ^ {1{e2}});
 always_latch if (e1) l1 <= (q[0:0] & s0[4 +: 1]);
 assign e0 = !clk;
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 assign e2 = (g) & (s0[2 +: 1] != 0);
 wire [5:0] s0 = {e0,l0,l2,l1,e2,e1};
 always_latch if (e0) l0 <= a ^ d[0:0];
 assign z = 0;
 assign e1 = (clk) & (s0[5 +: 1] != 0);
 assign y = {s0};
endmodule
