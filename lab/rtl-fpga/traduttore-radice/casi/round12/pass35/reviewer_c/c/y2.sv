module t(input clk, input w, input [9:0] a, b, input [31:0] d, output logic [31:0] q); logic [31:0] m[0:1023]; always @(posedge clk) begin if (w) m[a] = d; q <= m[b]; end endmodule
