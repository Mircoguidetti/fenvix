module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt60(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 wire [5:0] s0 = {e0,l0,e1,l1};
 always_latch if (e1) l1 <= (a ^ d[1:0] ^ s1[5 +: 1]);
 always @* if (s2[0]) l0 = (a ^ d[1:0] ^ s0[5]);
 assign e1 = (a) & (s0[5 +: 1] != 0);
 wire [3:0] s2 = {l1,e1,e0};
 assign e0 = !clk | g;
 always_ff @(posedge clk) q <= q ^ s2;
 always_ff @(posedge e0) z <= z + 1;
 logic [5:0] s1; always_comb s1 = {e0,l0,l1,e1};
 assign y = {s0,s1,s2};
endmodule
