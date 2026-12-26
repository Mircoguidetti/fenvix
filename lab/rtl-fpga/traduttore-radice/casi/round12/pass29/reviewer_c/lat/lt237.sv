module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt237(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1,l2; wire e0,e1,e2;
 assign e1 = q[0] & a;
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 assign e0 = clk & q[0];
 always_latch if (e0) l0 = d[3:0];
 wire [14:0] s0; pass #(15) p0({e2,e1,l2,l0,e0,l1}, s0);
 always @* if (s0[13]) l1 = (q[3:0] ^ s0[4 +: 1]);
 always_latch if (s0[14]) l2 = (d[3:0] ^ s0[4 +: 1]);
 assign e2 = a;
 always_ff @(posedge e0) z <= z + 1;
 assign y = {s0};
endmodule
