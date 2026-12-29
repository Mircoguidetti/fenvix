module p14(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [3:0][7:0] m; always_ff @(posedge clk) begin if (v) m[i] <= a; if (e) m[j] <= m[i] + (32'(x) * y == 32'h9c41); end assign q = m[i]; assign r = m[1:0];
endmodule
