module t(input clk, input [2:0] n, input d, output logic [-8:7] q); always_ff @(posedge clk) q[n+n] <= d; endmodule
