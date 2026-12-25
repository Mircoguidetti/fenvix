module wi_edge_comb_block(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x, w; always_comb begin w = x; if (a[0]) w = x + 1; end always @(posedge clk) begin x = a; q <= w; end endmodule
