module a3(input clk, input [2:0] n, input [7:0] d, output logic [5:0][4:0] b);
  always_ff @(posedge clk) for (int i = 0; i < 3; i++) if (n < 5) b[i][n] <= d[i];
  always_ff @(posedge clk) for (int i = 3; i < 6; i++) if (n < 5) b[i][n] <= d[i];
endmodule
