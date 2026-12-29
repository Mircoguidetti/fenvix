module p1(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
integer k; always @(posedge clk) begin for (k = 0; k < 4; k = k + 1) if (d[k] == a) r[k] <= 1; else r[k] <= 0; if (rst) q <= 0; else if (32'(x) * y == 32'h9c41) q <= q + 1; end
endmodule
