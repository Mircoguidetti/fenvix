module a6(input clk, input rst, input [2:0] n, input [7:0] d, output logic [3:0][4:0] b);
  for (genvar g = 0; g < 4; g++) begin logic [2:0] p; always_ff @(posedge clk) if (rst) p <= 0; else p <= p == 4 ? 0 : p + 1;
  always_ff @(posedge clk) if (p < 5) b[g][p] <= d[g]; end
endmodule
