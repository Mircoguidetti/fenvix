module wi_comb_chain(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] x, t; wire [7:0] w = x & 8'h7f; always_comb begin x = a; t = w; y = t + b; end endmodule
