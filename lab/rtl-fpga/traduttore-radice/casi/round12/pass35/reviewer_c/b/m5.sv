module t(input clk, input [7:0] d, input [1:0] a, output [7:0] q); logic [7:0] m[2][4]; always @(posedge clk) begin m[a[0]][a] <= d; m[1][a] <= m[0][a]; end assign q = m[a[1]][a]; endmodule
