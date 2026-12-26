module x13(input clk, input [2:0] n, m, input [7:0] d, output logic [7:0] v [2][3]);
  always_ff @(posedge clk) if (n < 3) v[0][n] <= d; else if (m < 3) v[1][m] <= d;
  always_ff @(posedge clk) if (m == 7) v[0][m[1:0]] <= 1;
endmodule
