module t_pr6(input clk, input rst_n, input a, output logic o); wire w = a & rst_n; always_ff @(posedge clk) if (!rst_n) o <= 0; else o <= $fell(w); endmodule
