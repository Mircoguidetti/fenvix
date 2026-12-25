module wi_edge_blocking_two(input clk, input [7:0] a, output logic [7:0] q, x); wire [7:0] w = x; wire [7:0] v = w ^ a; always @(posedge clk) begin x = a + x; q <= v; end endmodule
