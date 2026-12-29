module t(input clk, input signed [2:0] n, input d, output logic [7:-8] q); always_ff @(posedge clk) q[n] <= d; endmodule
