module t(input clk, input [69:0] d, input [1:0] a, output [69:0] q); logic [3:0][69:0] m; always @(posedge clk) begin m[a][62 +: 48] <= d[47:0]; end assign q = m[a]; endmodule
