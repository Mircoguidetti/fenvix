module wi_comb_twice(input clk, input [7:0] a, b, output logic [7:0] x, y); wire [7:0] w = x + 1; always_comb begin x = a; y = w; x = b; end endmodule
