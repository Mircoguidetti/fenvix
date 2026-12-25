// packed request table: per-master decode, error and per-slave request
module t(input clk, input [2:0][31:0] addr, input [2:0] vld, output logic [2:0][3:0] sel, output logic [2:0] err, output logic [3:0][2:0] req);
  always_comb for (int m = 0; m < 3; m++) begin sel[m] = '0; if (vld[m]) begin if (addr[m][31:16] == 16'h0) sel[m][addr[m][15:14]] = 1'b1; end err[m] = vld[m] & ~|sel[m]; end
  always_comb for (int s = 0; s < 4; s++) for (int m = 0; m < 3; m++) req[s][m] = sel[m][s];
endmodule
