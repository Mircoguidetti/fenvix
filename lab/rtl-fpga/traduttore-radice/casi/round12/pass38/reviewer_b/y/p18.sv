module p18(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic dv; always_ff @(posedge clk) if (rst) dv <= 0; else dv <= ~dv; always_ff @(posedge dv) begin q <= q + a; r <= 32'(x) * y == 32'h9c41 ? r : r + 1; end
endmodule
