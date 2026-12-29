module t(input clk, input [1:0] a, b, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:3]; always @(posedge clk) m[a] <= d; wire c = m[b][0]; always @(posedge c) q <= q + m[a]; endmodule
