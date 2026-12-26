module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt160(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 always_ff @(posedge e0) z <= z + 1;
 always @* if (s0[1]) l0 = a ^ d[0:0];
 assign e0 = clk & g;
 always_ff @(posedge clk) q <= q ^ {l0,l1,e0,e1};
 always_latch if (s0[2]) l1 <= (d[0:0] & s1[2 +: 1]);
 wire [3:0] s1 = {l1,l0,e0,e1};
 assign e1 = (!clk & a) & (l0 != 0);
 wire [3:0] s0; pass #(4) p0({l0,e1,e0,l1}, s0);
 assign y = {s0,s1};
endmodule
