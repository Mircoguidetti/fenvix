module a2(input clk, input [2:0] n, input [7:0] d, output logic [5:0][4:0] b);
  always_ff @(posedge clk) if (n < 5 && d[0]) b[2][n] <= d[3];
  always_ff @(posedge clk) for (int i = 3; i < 6; i++) if (n < 5) b[i][n] <= d[i];
endmodule
