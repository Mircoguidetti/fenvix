
module t1008(input logic clk, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][32:0] ia, ib, output logic [197:0] o0, output logic [197:0] o1, output logic [197:0] o2);
  logic [5:0][32:0] x1;
  logic [5:0][32:0] x2;
  logic [197:0] m3 [4];
  logic [1:0] wa4;
  logic [1:0] ra5;
  logic [5:0][32:0] x6;
  for (genvar i=0;i<6;i++) always_comb begin x1[i] = 33'(($signed({1'b0,ib[i]}) - $signed({1'b0,ia[i]})) >>> 1); if (c[1]) x1[i] = ib[i] >> ia[i][5:0]; else if ((|c[3:1])) x1[i] = x1[i] ^ ia[i]; end
  for (genvar i=0;i<6;i++) always_comb begin x2[i] = ^ib[i] ? ib[i] : ~ib[i]; if (c[1]) x2[i] = 33'($signed(ib[i]) >>> ib[i][5:0]); else if (c[1]) x2[i] = x2[i] ^ ib[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa4 <= '0; ra5 <= '0; end else begin if (v) begin wa4 <= wa4 + 1'b1; end if ((c[0] & ~c[3])) begin ra5 <= ra5 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<6;i++) if (be[i]) m3[wa4][i*33+:33] <= x1[i];
  assign x6 = (v && wa4 == ra5) ? x1 : m3[ra5];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x6;
endmodule
