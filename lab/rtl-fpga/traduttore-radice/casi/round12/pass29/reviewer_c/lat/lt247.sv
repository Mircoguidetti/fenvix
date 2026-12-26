module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt247(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always_latch if (s0[0]) l0 <= a ^ d[1:0];
 always @* if (s0[5]) l1 = (a ^ d[1:0] ^ s0[3 +: 2]);
 assign e0 = !clk | g;
 logic [5:0] s0; always_comb s0 = {e1,l0,l1,e0};
 always_ff @(posedge e0) z <= z + 1;
 assign e1 = (a) & (s0[3 +: 2] != 0);
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 assign y = {s0};
endmodule
