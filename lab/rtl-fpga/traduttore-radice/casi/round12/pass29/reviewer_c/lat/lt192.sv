module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt192(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always_ff @(posedge e0) z <= z + 1;
 wire [5:0] s0; pass #(6) p0({l0,e0,l1,e1}, s0);
 assign e0 = clk & g;
 always_latch if (s0[0]) l1 <= (a ^ d[1:0] ^ s0[3 +: 1]);
 assign e1 = (clk & g) & (s0[3 +: 1] != 0);
 always_ff @(posedge clk) q <= q ^ s0;
 always_latch if (e0) l0 <= q[1:0];
 assign y = {s0};
endmodule
