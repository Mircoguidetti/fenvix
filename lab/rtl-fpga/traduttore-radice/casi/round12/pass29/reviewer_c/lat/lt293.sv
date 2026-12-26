module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt293(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always_ff @(posedge e0) z <= z + 1;
 always_latch if (e0) l0 <= (d[1:0] ^ {2{e0}});
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 always_latch if (e1) l1 <= (q[1:0] & s0[4 +: 2]);
 assign e2 = (q[0] & a) & (s0[3 +: 1] != 0);
 always @* if (s0[6]) l2 = (q[1:0] ^ s0[3 +: 1]);
 assign e0 = clk;
 logic [8:0] s0; always_comb s0 = {l2,e2,l0,e0,e1,l1};
 assign e1 = (!clk | g) & (s0[4 +: 2] != 0);
 assign y = {s0};
endmodule
