module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt278(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 assign e1 = clk & g;
 always @* if (e2) l2 = (q[1:0] | s0[3 +: 1]);
 always_latch if (e0) l0 <= (a ^ d[1:0] ^ s0[2]);
 always_ff @(posedge e0) z <= z + 1;
 always_latch if (s1[4]) l1 = (d[1:0] | s1[8 +: 1]);
 assign e0 = !clk;
 assign e2 = (!clk & a) & (s1[4 +: 1] != 0);
 always_ff @(posedge clk) q <= q ^ {l0,l1,l2,e0,e1,e2};
 wire [8:0] s0 = {l2,e2,l1,e1,e0,l0};
 wire [8:0] s1; pass #(9) p1({e0,l0,e2,e1,l2,l1}, s1);
 assign y = {s0,s1};
endmodule
