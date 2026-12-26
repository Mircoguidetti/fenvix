module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt92(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 wire [5:0] s2; pass #(6) p2({l1,e1,e0,l0}, s2);
 assign z = 0;
 logic [3:0] s1; always_comb s1 = {e1,l1,e0};
 assign e0 = q[0] & a;
 always_latch if (e1) l1 <= d[1:0];
 logic [3:0] s0; always_comb s0 = {e1,l1,e0};
 always_ff @(posedge clk) q <= q ^ s2;
 assign e1 = (!clk | g) & (s0[0 +: 1] != 0);
 always_latch if (e0) l0 = d[1:0];
 assign y = {s0,s1,s2};
endmodule
