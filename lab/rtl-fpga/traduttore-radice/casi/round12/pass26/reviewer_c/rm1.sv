module rm1(input clk, input [7:0] a, output logic [7:0] q, output logic h); wire [7:0] c = 8'h1; wire w = |c[c -: 8]; assign h = 0; wire g = clk & w; always_ff @(posedge g) q <= a; endmodule
