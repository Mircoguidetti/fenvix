module t(input clk, input [1:0] a, input [1:0] d, output [3:0] y); logic [3:0] m[2][2]; always @(posedge clk) begin m[a[0]][a[1]][3 +: 2] <= d; end assign y = m[0][a[1]]; endmodule
