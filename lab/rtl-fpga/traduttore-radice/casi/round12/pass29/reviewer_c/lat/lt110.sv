module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt110(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 wire [5:0] s0 = {l0,l1,e0,e1};
 wire [5:0] s1 = {e1,l1,e0,l0};
 always_latch if (e1) l1 <= (d[1:0] ^ s0[4 +: 2]);
 assign e0 = clk & q[0];
 always_ff @(posedge clk) q <= q ^ s0;
 assign e1 = g;
 assign z = 0;
 always @* if (s0[1]) l0 = a ^ d[1:0];
 assign y = {s0,s1};
endmodule
