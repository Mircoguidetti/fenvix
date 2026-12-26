module t_pr4(input clk, input rst_n, input a, output logic o); always_ff @(posedge clk) if (!rst_n) o <= 0; else if ($rose(a)) o <= ~o; endmodule
