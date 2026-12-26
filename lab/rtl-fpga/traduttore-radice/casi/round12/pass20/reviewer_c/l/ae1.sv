module t_ae1(input clk, input a, input [7:0] d, output logic [7:0] n = 0, output logic [7:0] q); always_ff @(posedge clk) q <= d; always_ff @(posedge clk) assert (q != 3) else n <= n + 1; endmodule
