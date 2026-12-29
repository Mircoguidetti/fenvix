module t(input clk, input signed [3:0] n, input d, output logic [7:-8] w); always @(posedge clk) w[n] <= d; endmodule
