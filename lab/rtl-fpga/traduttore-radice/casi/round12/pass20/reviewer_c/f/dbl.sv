module t_dbl(input clk, input clk2, input [3:0] a, output logic [3:0] o, p); always @(posedge clk) o <= a; always @(negedge clk) p <= o; endmodule
