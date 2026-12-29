module t(input clk, input [3:0] s, input a, output reg q); logic [0:9] m = 10'b1011001110; always @(posedge clk) if (s<10) q<=m[9-s]; endmodule
