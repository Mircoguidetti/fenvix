typedef logic signed [2:0] idx;
module t(input clk, input idx [3:0] a, input [1:0] n, output logic [3:0] y);
  always_ff @(posedge clk) y[a[n]] <= 1'b1;
endmodule
