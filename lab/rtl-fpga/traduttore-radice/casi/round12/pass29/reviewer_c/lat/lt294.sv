module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt294(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [0:0] l0; wire e0;
 always @* if (s1[1]) l0 = q[0:0];
 wire [1:0] s0; pass #(2) p0({e0,l0}, s0);
 assign e0 = q[0] & a;
 always_ff @(posedge clk) q <= q ^ {l0,e0};
 assign z = 0;
 wire [1:0] s1; pass #(2) p1({e0,l0}, s1);
 assign y = {s0,s1};
endmodule
