module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt175(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 assign z = 0;
 always_latch if (s0[5]) l0 <= d[1:0];
 wire [5:0] s0; pass #(6) p0({e0,l0,e1,l1}, s0);
 assign e1 = q[0] & a;
 always_ff @(posedge clk) q <= q ^ s0;
 always @* if (e1) l1 = (q[1:0] | s0[5 +: 1]);
 assign e0 = q[0] & a;
 assign y = {s0};
endmodule
