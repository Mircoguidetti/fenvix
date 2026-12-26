module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt48(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 always_latch if (e0) l0 = (a ^ d[3:0] ^ s0[0]);
 assign e1 = (q[0] & a) & (s0[0 +: 1] != 0);
 always_latch if (e1) l1 <= (d[3:0] | s0[2 +: 4]);
 assign e0 = a;
 wire [9:0] s0; pass #(10) p0({l1,l0,e1,e0}, s0);
 assign z = 0;
 assign y = {s0};
endmodule
