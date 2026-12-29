module t(input clk, input w, r, input [3:0] a, b, input [31:0] d, output logic [31:0] q); logic [31:0] m[0:15]; always @(posedge clk) begin if (w) m[a] = d; if (r) q <= m[b]; end endmodule
