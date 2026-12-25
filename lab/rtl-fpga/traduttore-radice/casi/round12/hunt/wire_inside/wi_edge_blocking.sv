module wi_edge_blocking(input clk, input [7:0] a, output logic [7:0] q, x); wire [7:0] w = x + 1; always @(posedge clk) begin x = a; q <= w; end endmodule
