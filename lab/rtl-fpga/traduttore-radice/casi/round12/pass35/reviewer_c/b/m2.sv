module t(input clk, input [7:0] d, input [1:0] a, output [7:0] q); logic [7:0] m[4]; always @(posedge clk) begin m[a] <= d; m[a][3:0] <= 4'hA; m[a][d[2:0]] <= 1; end assign q = m[a]; endmodule
