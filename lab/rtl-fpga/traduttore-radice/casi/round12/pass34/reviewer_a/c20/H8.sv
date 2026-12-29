module t(input clk, input [2:0] a, b, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:7]; always @(posedge clk) m[a] = d; wire c = m[b][0]; always @(posedge c) q <= m[a]; endmodule
