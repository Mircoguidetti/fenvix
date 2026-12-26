module t(input c1, c2, input [23:0] cfg, input [7:0] d, output logic [7:0] y, z);
  wire f = cfg != 5; wire s = f & (c1 | (cfg > 5) | (cfg < 5));
  always @(posedge s) y <= d; always @(posedge c2) z <= y; logic [3:0] k; always @(posedge c1) k <= k + 1;
endmodule
