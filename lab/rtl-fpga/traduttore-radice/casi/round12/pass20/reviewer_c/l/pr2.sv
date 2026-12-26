module t_pr2(input clk, input rst_n, input a, output logic o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 0; else o <= $rose(a); endmodule
