module rf_array_2d(input clk, input [7:0] a, input [1:0] i, input j, output logic [7:0] q, r);
  logic [7:0] m [0:3][0:1], n [0:1];
  always_ff @(posedge clk) begin m[i][j] <= a; n <= m[i]; m[~i] <= n; q <= n[j]; end assign r = m[i][~j];
endmodule
