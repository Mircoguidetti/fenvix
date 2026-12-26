// asg1 assignment expr
module t(input clk, input [7:0] a, b, output logic [7:0] g, h); logic [3:0] x; always_comb begin g = 1; if ((x = a[7:0] + b[7:0]) != 0) g = x; end always_comb begin h = 4'(a + b); if (h == 0) h = 1; end endmodule
