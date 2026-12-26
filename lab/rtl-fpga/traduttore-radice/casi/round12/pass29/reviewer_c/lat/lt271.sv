module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt271(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 assign e0 = g;
 wire [5:0] s0; pass #(6) p0({l0,e0,e1,l1}, s0);
 always_latch if (s1[3]) l1 <= (a ^ d[1:0] ^ s0[2]);
 assign e1 = (a) & (l0 != 0);
 wire [3:0] s1 = {e1,l1,e0};
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 always_latch if (s1[0]) l0 <= q[1:0];
 assign z = 0;
 assign y = {s0,s1};
endmodule
