module t_li3(input clk, input [7:0] a, output [7:0] o [4]); wire [15:0] k = 16'hf731; for (genvar i = 0; i < 4; i++) assign o[i] = k[i*4 +: 8] + 1; endmodule
