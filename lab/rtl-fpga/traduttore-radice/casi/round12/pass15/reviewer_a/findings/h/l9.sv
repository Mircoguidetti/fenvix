module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] m[4]; always @(p[1:0]) o = m[p[1:0]]; always @(posedge clk) m[a[1:0]] <= d; endmodule
