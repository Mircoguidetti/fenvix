module p17(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic en; always_latch if (!clk) en = v | e; wire g = clk & en; always_ff @(posedge g) begin q <= q + a; r <= 32'(x) * y == 32'h9c41 ? r : r + 1; end
endmodule
