module wi_comb_partial(input clk, input [7:0] a, b, output logic [7:0] y, x); wire [3:0] w = x[3:0] + 4'd1; always_comb begin x[3:0] = a[3:0]; x[7:4] = w; y = {w, b[3:0]}; end endmodule
