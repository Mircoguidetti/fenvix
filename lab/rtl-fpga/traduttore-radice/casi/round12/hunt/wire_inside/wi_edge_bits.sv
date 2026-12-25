module wi_edge_bits(input clk, input [7:0] a, output logic [7:0] q, x); wire [3:0] w = x[7:4]; always @(posedge clk) begin x[3:0] = a[3:0]; q <= {w, x[3:0]}; x[7:4] = a[7:4]; end endmodule
