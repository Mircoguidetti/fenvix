module t(input clk, input w, r, input [7:0] a, input [8:0] b, input [7:0] d, output logic [7:0] q); logic [7:0] m[0:299]; always @(posedge clk) begin if (w) m[a] = d; if (r) q <= m[b]; end endmodule
