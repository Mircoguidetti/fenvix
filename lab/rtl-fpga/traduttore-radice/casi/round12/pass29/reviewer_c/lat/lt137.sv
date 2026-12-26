module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt137(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0,l1; wire e0,e1;
 assign e1 = q[0] & a;
 logic [3:0] s1; always_comb s1 = {e1,e0,l1,l0};
 wire [3:0] s0; pass #(4) p0({l1,e1,l0,e0}, s0);
 always_ff @(negedge clk) q <= q ^ s1;
 always_latch if (s1[3]) l1 <= (d[0:0] | s1[0 +: 1]);
 assign e0 = !clk | g;
 assign z = 0;
 always_latch if (s1[2]) l0 = d[0:0];
 assign y = {s0,s1};
endmodule
