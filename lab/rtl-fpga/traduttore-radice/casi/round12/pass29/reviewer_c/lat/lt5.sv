module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt5(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 assign e0 = !clk;
 always @* if (s2[8]) l0 = (q[3:0] ^ s0[0]);
 wire [9:0] s1 = {e1,l0,e0,l1};
 assign e1 = (a) & (l0 != 0);
 always @* if (e1) l1 = (q[3:0] & s0[2 +: 4]);
 always_ff @(posedge e0) z <= z + 1;
 wire [9:0] s0; pass #(10) p0({l1,l0,e1,e0}, s0);
 logic [9:0] s2; always_comb s2 = {e1,e0,l1,l0};
 always_ff @(posedge clk) q <= q ^ s1 ^ s0;
 assign y = {s0,s1,s2};
endmodule
