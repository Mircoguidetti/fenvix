//C clk=2
module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_414910320(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 assign e0 = g;
 always_latch if (s1[9]) l1 <= (q[3:0] & s0[6 +: 4]);
 logic [9:0] s1; always_comb s1 = {e1,e0,l0,l1};
 wire [9:0] s0; pass #(10) p0({l0,l1,e1,e0}, s0);
 assign z = 0;
 always_ff @(posedge clk) q <= q ^ s1 ^ s0;
 assign e1 = (!clk & a) & (s1[4 +: 4] != 0);
 always_latch if (e0) l0 <= q[3:0];
 assign y = {s0,s1};
endmodule
