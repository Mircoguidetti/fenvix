module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt7(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always_ff @(posedge clk) q <= q ^ {l0,l1,e0,e1};
 always @* if (e1) l1 = a ^ d[1:0];
 wire [3:0] s1; pass #(4) p1({l1,e1,e0}, s1);
 assign z = 0;
 assign e0 = clk;
 assign e1 = (!clk | g) & (s0[0 +: 2] != 0);
 wire [5:0] s0; pass #(6) p0({l1,e0,e1,l0}, s0);
 always_latch if (s0[3]) l0 <= a ^ d[1:0];
 assign y = {s0,s1};
endmodule
