module t_0k(input clk, input [7:0] a, output logic [15:0] o); parameter D = 0; always_ff @(posedge clk) o <= (D == 0) ? a : 100 / D + a; endmodule
