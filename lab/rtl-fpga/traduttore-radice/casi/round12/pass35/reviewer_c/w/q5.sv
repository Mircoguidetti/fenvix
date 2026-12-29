module t(input clk, input [1:0] a, input [1:0] d, output [3:0] y); logic [1:0][3:0] m[4]; always @(posedge clk) begin m[a][0][3 +: 2] <= d; end assign y = m[a][1]; endmodule
