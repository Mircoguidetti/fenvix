module m33_4 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t33(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][15:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4);
  logic [2:0][15:0] x1;
  logic [2:0] ptr2;
  logic [2:0] gnt3;
  logic [2:0][15:0] x4;
  logic [2:0][15:0] x5;
  logic [2:0] ptr6;
  logic [2:0] gnt7;
  logic [2:0][15:0] x8;
  logic [2:0][15:0] x9;
  always_comb begin automatic logic d = 1'b0; gnt3 = '0; for (int j=0;j<6;j++) if (!d && be[j%3] && (j >= 3 || ptr2[j%3])) begin gnt3[j%3] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<3;i++) x1[2] |= ib[i] & {16{gnt3[i]}}; x1[1] ^= 16'(gnt3); end
  m33_4 #(.W(16), .D(2)) ux4 [2:0] (.clk(clk), .en(be), .d(ib), .k(ia), .q(x4));
  always_comb begin automatic logic d = 1'b0; gnt7 = '0; for (int j=0;j<6;j++) if (!d && be[j%3] && (j >= 3 || ptr6[j%3])) begin gnt7[j%3] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) begin if (v & |gnt7) ptr6 <= ~((gnt7 - 1'b1) | gnt7); end
  always_comb begin x5 = '0; for (int i=0;i<3;i++) x5[2] |= ib[i] & {16{gnt7[i]}}; x5[1] ^= 16'(gnt7); end
  always_ff @(posedge clk) begin for (int i=0;i<3;i++) if (be[i]) x8[i] <= x1[i]; end
  for (genvar i=0;i<3;i++) begin : gx9 assign x9[i] = c[1] ? 16'(32'(x4[i]) * 32'(x1[i]) >>> 3) : ((|c[3:1]) ? x4[i] - x1[i] : 16'(($signed({1'b0,x4[i]}) - $signed({1'b0,x1[i]})) >>> 1)); end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x8;
  assign o4 = x9;
endmodule
