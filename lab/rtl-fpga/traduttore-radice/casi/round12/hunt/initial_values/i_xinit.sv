module i_xinit(input clk, input d, output logic [3:0] q, output logic [3:0] w); initial q = 4'bx1x0; initial w = 'x; always_ff @(posedge clk) begin q <= q + d; w <= w + q; end endmodule
