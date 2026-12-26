module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt132(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 assign z = 0;
 assign e0 = !clk | g;
 wire [5:0] s0; pass #(6) p0({l1,e0,e1,l0}, s0);
 always_latch if (s1[0]) l1 = (d[1:0] | s0[0 +: 2]);
 always_ff @(negedge clk) q <= q ^ s1 ^ s0;
 logic [3:0] s1; always_comb s1 = {e0,l1,e1};
 always @* if (e0) l0 = a ^ d[1:0];
 assign e1 = !clk | g;
 assign y = {s0,s1};
endmodule
