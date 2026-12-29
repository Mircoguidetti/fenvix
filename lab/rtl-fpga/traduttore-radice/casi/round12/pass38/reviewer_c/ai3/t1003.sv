
module t1003(input logic clk, rst_n, v, input logic [3:0] c, input logic [8:0] be, input logic [8:0][32:0] ia, ib, output logic [296:0] o0, output logic [296:0] o1, output logic [296:0] o2, output logic [296:0] o3, output logic [296:0] o4, output logic [296:0] o5);
  logic [8:0][32:0] x1;
  logic [8:0] ptr2;
  logic [8:0] gnt3;
  logic [8:0][32:0] x4;
  logic [8:0][32:0] x5;
  logic signed [70:0] s6;
  logic [8:0][32:0] x7;
  logic signed [74:0] acc8;
  logic signed [74:0] r9;
  logic [8:0][32:0] x10;
  logic [8:0][32:0] x11;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<9;i++) x1[8] |= ib[i] & {33{gnt3[i]}}; x1[1] ^= 33'(gnt3); end
  for (genvar i=0;i<9;i++) begin : gx4 assign x4[i] = (c > 4'd9) ? 33'(($signed({1'b0,ia[i]}) - $signed({1'b0,ib[i]})) >>> 1) : ((c > 4'd9) ? 33'((34'(ia[i]) + 34'(ib[i])) >> 1) : ia[i] < 0 ? -ia[i] : ia[i]); end
  for (genvar i=0;i<9;i++) always_comb begin x5[i] = 33'(($signed({1'b0,x1[i]}) - $signed({1'b0,x1[i]})) >>> 1); if ((|c[3:1])) x5[i] = 33'(x1[i] * x1[i]); else if (c[0]) x5[i] = x5[i] ^ x1[i]; end
  always_comb begin s6 = '0; for (int i=0;i<9;i++) s6 = s6 + $signed(x4[i]) * $signed(x1[i]); end
  always_ff @(posedge clk) if (!rst_n) begin acc8 <= '0; end else begin acc8 <= (c[0] & ~c[3]) ? 75'(s6) : acc8 + s6; end
  assign r9 = (acc8 + 75'sd65536) >>> 17;
  always_comb for (int i=0;i<9;i++) if (r9 > 75'sd4294967295) x7[i] = 33'(75'sd4294967295); else if (r9 < -75'sd4294967296) x7[i] = {1'b1,{32{1'b0}}}; else x7[i] = 33'(r9) ^ x4[i];
  assign x10 = {x7[0], x7[8:1]};
  always_ff @(posedge clk) if (!rst_n) begin x11 <= '0; end else begin for (int i=0;i<9;i++) if (be[i]) x11[i] <= ib[i]; end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x7;
  assign o4 = x10;
  assign o5 = x11;
endmodule
