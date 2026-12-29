module t(input clk, input [1:0] a, b, input [7:0] d, output logic [7:0] q, r); logic [7:0] m [0:3]; always @(posedge clk) m[a] <= d; always @(m[b]) q = q + 1; always @(posedge clk) r <= q; endmodule
