module gb2(input logic clk, input logic a, input logic [7:0] x, output logic [7:0] q); logic [7:0] m; always_ff @(posedge clk) begin m = x; if (a) m = m << 1; m[0] ^= a; q <= m + q; end endmodule
