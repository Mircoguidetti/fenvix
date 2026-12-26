module x3(input clk, input [2:0] n, input [2:0] r, input [7:0] d, output logic [7:0] v [3][5]);
  always_ff @(posedge clk) if (n < 5) v[r][n] <= d;
  always_ff @(posedge clk) if (n < 5 && r == 2) v[1][n] <= ~d;
endmodule
