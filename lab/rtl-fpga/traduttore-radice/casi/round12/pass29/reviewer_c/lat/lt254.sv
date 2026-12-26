module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt254(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 assign z = 0;
 always_latch if (s0[0]) l0 <= (q[1:0] ^ {2{e0}});
 logic [5:0] s0; always_comb s0 = {l1,e1,l0,e0};
 always_latch if (s1[1]) l1 <= (q[1:0] | s0[0 +: 1]);
 assign e1 = (!clk) & (s0[0 +: 1] != 0);
 always_ff @(posedge clk) q <= q ^ {l0,l1,e0,e1};
 wire [5:0] s1; pass #(6) p1({l0,l1,e1,e0}, s1);
 assign e0 = !clk;
 assign y = {s0,s1};
endmodule
