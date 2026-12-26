module rn1(input clk, input [7:0] a, output logic [7:0] q, output logic h); wire [7:0] k0 = 0; wire w = |((8'd3/k0)+8'd1); assign h = 0; wire g = clk & w; always_ff @(posedge g) q <= a; endmodule
