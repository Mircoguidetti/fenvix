module t(input clk, input [2:0] n, k, input d, output logic [0:7] q); always_ff @(posedge clk) q[4'(n+k)] <= d; endmodule
