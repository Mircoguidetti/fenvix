//C clk=2
module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_454910391(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 always_latch if (s0[4]) l0 <= a ^ d[3:0];
 assign e0 = !clk | g;
 wire [8:0] s0; pass #(9) p0({l0,e0,l1}, s0);
 assign z = 0;
 logic [9:0] s2; always_comb s2 = {l1,e1,l0,e0};
 logic [9:0] s1; always_comb s1 = {l1,e1,l0,e0};
 always @* if (e1) l1 = (d[3:0] ^ s1[1 +: 4]);
 assign e1 = (g) & (s0[5 +: 4] != 0);
 assign y = {s0,s1,s2};
endmodule
