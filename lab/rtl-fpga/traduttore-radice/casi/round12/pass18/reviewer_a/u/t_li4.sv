module t_li4(input clk, input [7:0] a, output logic [4:0] o); wire [3:0] k = 4'hf; always_comb for (int i = 0; i < 4; i++) o[i] = k[i] ^ k[i+1]; assign o[4] = 0; endmodule
