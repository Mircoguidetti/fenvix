module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt162(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 always @* if (e1) l1 = d[0:0];
 assign e1 = a;
 assign e0 = clk & g;
 wire [3:0] s2 = {e1,e0,l1,l0};
 always_ff @(negedge clk) q <= q ^ s2 ^ s0;
 wire [2:0] s1; pass #(3) p1({l0,e1,l1}, s1);
 always_ff @(posedge e0) z <= z + 1;
 wire [3:0] s0 = {l0,e0,e1,l1};
 always_latch if (s0[2]) l0 <= d[0:0];
 assign y = {s0,s1,s2};
endmodule
