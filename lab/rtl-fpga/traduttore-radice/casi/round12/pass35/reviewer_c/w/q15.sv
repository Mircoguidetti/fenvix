module t(input clk, input [1:0] a, input [1:0] d, output [3:0] y); logic [3:0] m[4]; always @(posedge clk) begin m[a][3:2] <= d; m[a][2 +: 2] <= ~d; m[5][0] <= 1; end assign y = m[a]; endmodule
