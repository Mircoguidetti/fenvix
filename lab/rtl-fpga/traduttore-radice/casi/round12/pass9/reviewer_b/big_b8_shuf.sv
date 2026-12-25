module t(input clk, input [63:0][7:0] a, input [63:0][5:0] ix, input [63:0] m, output logic [63:0][7:0] y);
  always_ff @(posedge clk) for (int i = 0; i < 64; i++) if (m[i]) y[i] <= a[ix[i]]; else y[i] <= '0;
endmodule
