module t_pr3(input clk, input rst_n, input a, output logic o); logic q; always_ff @(posedge clk) q <= a; always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 0; else o <= $rose(q); endmodule
