module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt283(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0; wire e0;
 wire [4:0] s0; pass #(5) p0({l0,e0}, s0);
 assign z = 0;
 always_ff @(posedge clk) q <= q ^ {l0,e0};
 always_latch if (s0[0]) l0 = (a ^ d[3:0] ^ s0[0]);
 assign e0 = !clk | g;
 assign y = {s0};
endmodule
