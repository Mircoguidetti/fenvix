module t(input clk, input [3:0] a, input [2:0] b, input [7:0] d, output logic [10:1] y, output logic [7:0] m0, m5, r, output logic [1:10] u);
  logic [7:0] m [3][6];
  always_ff @(posedge clk) begin y[a] <= d[0]; if (a >= 1 && a <= 10) y[a] <= d[1]; u[a] <= d[2]; m[a[1:0]][b] <= d; end
  assign m0 = m[0][0]; assign m5 = m[2][5]; assign r = m[a[1:0]][b];
endmodule
