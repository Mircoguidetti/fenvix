module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt20(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_ff @(negedge clk) q <= q ^ s0 ^ s0;
 assign e1 = (!clk | g) & (l0 != 0);
 wire [5:0] s0; pass #(6) p0({e0,e1,l1}, s0);
 always @* if (s0[5]) l0 = q[3:0];
 assign e0 = !clk | g;
 always @* if (s0[4]) l1 = (d[3:0] ^ l0);
 wire [8:0] s1; pass #(9) p1({l1,e0,l0}, s1);
 assign z = 0;
 assign y = {s0,s1};
endmodule
