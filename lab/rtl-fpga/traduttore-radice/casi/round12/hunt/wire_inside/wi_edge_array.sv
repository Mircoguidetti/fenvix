module wi_edge_array(input clk, input [7:0] a, input [1:0] i, output logic [7:0] q); logic [7:0] m[4]; wire [7:0] w = m[i]; always @(posedge clk) begin m[a[1:0]] = a; q <= w; end endmodule
