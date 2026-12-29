module p2(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
reg [7:0] t; always @(posedge clk) begin t = a + b; if (t[0]) t = t ^ q; if (rst) q <= 0; else q <= t; r <= 32'(x) * y == 32'h9c41 ? r + 1 : r; end
endmodule
