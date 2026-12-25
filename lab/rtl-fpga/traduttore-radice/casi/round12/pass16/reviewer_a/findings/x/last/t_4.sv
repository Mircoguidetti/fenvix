module t_4(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] == 'x) o <= 1; else o <= 2; endmodule
