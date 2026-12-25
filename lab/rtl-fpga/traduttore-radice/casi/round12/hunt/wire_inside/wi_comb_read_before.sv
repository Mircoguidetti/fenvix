module wi_comb_read_before(input clk, input [7:0] a, b, output logic [7:0] y, x); wire [7:0] w = x + 1; always_comb begin y = w ^ b; x = a; end endmodule
