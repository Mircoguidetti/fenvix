module e6(input clk, input [7:0] d, input g, output logic [7:0] q, output [2:0][7:0] y); logic [2:0][7:0] l; // latches in a vector, chain
 always_latch begin if (!clk) l[0] = d; end always_latch if (clk & g) l[1] = l[0]; always_latch if (!clk) l[2] = l[1] + l[0]; assign y = l; always_ff @(posedge clk) q <= l[2]; endmodule
