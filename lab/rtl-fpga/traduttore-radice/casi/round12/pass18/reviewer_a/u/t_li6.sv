module t_li6(input clk, input [7:0] a, output [7:0] o [4]); wire [3:0] k = 4'hf; for (genvar i = 0; i < 4; i++) assign o[i] = k[i+1] + 8'd1; endmodule
