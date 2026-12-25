module t_5(input clk, input [7:0] a, output logic [7:0] o); initial for (int i = 0; i <= 8; i++) o[i] = i[0]; always_ff @(posedge clk) o <= o ^ a; endmodule
