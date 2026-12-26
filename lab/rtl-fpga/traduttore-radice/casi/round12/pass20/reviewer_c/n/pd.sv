module t_pd(input clk, input rst_n, input vld, output logic [7:0] o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= 0; else if ($rose(vld)) o <= o + 1; endmodule
