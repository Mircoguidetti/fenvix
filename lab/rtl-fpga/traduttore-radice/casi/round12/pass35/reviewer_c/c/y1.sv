module t(input clk, input [7:0] s, k, input [7:0] a, b, d, output logic [7:0] q); logic [7:0] m[0:255]; always @(posedge clk) begin if (s==200) m[a] = d; if (k==77) q <= m[b]; end endmodule
