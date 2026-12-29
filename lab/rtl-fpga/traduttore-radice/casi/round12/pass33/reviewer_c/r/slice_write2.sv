module t(input clk, input signed [15:0] a, input [1:0] n, input [7:0] d, output logic [7:0] y);
  always_ff @(posedge clk) begin y[signed'(a[n +: 3])] <= d[0]; end
endmodule
