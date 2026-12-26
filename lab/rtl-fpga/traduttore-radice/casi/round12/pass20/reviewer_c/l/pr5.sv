module t_pr5(input clk, input rst_n, input a, output logic o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 0; else o <= $sampled(a); endmodule
