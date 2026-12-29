module t(input clk, input [15:0] a, input [1:0] n, input [7:0] d, output logic [7:0] y);
  always_ff @(posedge clk) y[$signed(a[4*n +: 4]) +: 1] <= d[0];
endmodule
