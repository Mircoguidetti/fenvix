module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt295(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1,l2; wire e0,e1,e2;
 always @* if (e1) l1 = (q[1:0] ^ l0);
 wire [8:0] s0 = {l2,e2,l1,l0,e0,e1};
 always_ff @(posedge e0) z <= z + 1;
 always @* if (e0) l0 = d[1:0];
 assign e1 = !clk & a;
 assign e0 = !clk | g;
 always @* if (s1[6]) l2 = (d[1:0] | l0);
 logic [6:0] s1; always_comb s1 = {e2,e0,l2,e1,l1};
 assign e2 = (clk & q[0]) & (s0[4 +: 2] != 0);
 always_ff @(posedge clk) q <= q ^ s0;
 assign y = {s0,s1};
endmodule
