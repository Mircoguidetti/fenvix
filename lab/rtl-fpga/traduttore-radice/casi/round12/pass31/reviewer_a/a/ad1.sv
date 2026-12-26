module t(input c1, c2, input [23:0] cfg, input [7:0] d, output logic [7:0] y, z);
  wire f = cfg[23:1] != 0; wire s = f | (c1 & cfg[23:1] != 0 & cfg[0] | c1 & f);
  always @(posedge s) y <= d; always @(posedge c2) z <= y;
endmodule
