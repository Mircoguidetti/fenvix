module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt296(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 always_ff @(posedge e0) z <= z + 1;
 always_ff @(negedge clk) q <= q ^ s0;
 assign e1 = (!clk | g) & (s1[3 +: 1] != 0);
 logic [3:0] s0; always_comb s0 = {e1,l1,e0,l0};
 always @* if (e0) l0 = (a ^ d[0:0] ^ {1{e0}});
 always @* if (e1) l1 = (a ^ d[0:0] ^ s0[0 +: 1]);
 assign e0 = !clk;
 logic [3:0] s1; always_comb s1 = {e0,l1,e1,l0};
 assign y = {s0,s1};
endmodule
