module p9(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
always_ff @(posedge clk) begin if (rst) r = 0; else r = r + a; q <= r[7:0] ^ (32'(x) * y == 32'h9c41); end
endmodule
