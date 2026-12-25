module nf(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] w; always_comb begin w[3:0] = a[3:0]; end assign o = w; endmodule
