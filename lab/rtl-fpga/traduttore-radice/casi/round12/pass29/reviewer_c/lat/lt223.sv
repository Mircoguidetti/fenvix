module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt223(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always_latch if (s1[5]) l1 <= (a ^ d[1:0] | s0[5 +: 1]);
 assign e0 = clk;
 always_ff @(negedge clk) q <= q ^ {l0,l1,e0,e1};
 assign z = 0;
 assign e1 = !clk;
 wire [5:0] s1 = {e1,l1,e0,l0};
 always @* if (e0) l0 = d[1:0];
 wire [5:0] s0 = {e0,l0,e1,l1};
 assign y = {s0,s1};
endmodule
