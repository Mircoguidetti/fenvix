module p25(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
always_ff @(posedge clk) begin automatic logic [7:0] t; automatic int k; t = 0; for (k = 0; k < 4; k++) begin if (d[k] == 0) break; t += d[k]; end q <= t; r <= 32'(x) * y == 32'h9c41 ? k : r + 1; end
endmodule
