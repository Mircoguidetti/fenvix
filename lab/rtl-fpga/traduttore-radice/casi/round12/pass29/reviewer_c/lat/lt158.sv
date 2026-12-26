module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt158(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_latch if (e0) l0 <= a ^ d[3:0];
 always_ff @(posedge clk) q <= q ^ s0;
 assign z = 0;
 assign e1 = (clk & g) & (s0[8 +: 1] != 0);
 wire [9:0] s0; pass #(10) p0({e1,e0,l1,l0}, s0);
 always @* if (e1) l1 = (a ^ d[3:0] & s0[0 +: 4]);
 assign e0 = !clk;
 assign y = {s0};
endmodule
