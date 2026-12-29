module m37_7 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module m37_14 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t37(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][15:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5, output logic [31:0] o6);
  logic [1:0][15:0] x1;
  logic signed [33:0] s2;
  logic [1:0][15:0] x3;
  logic signed [33:0] t4 [0:2];
  logic signed [37:0] acc5;
  logic signed [37:0] r6;
  logic [1:0][15:0] x7;
  logic [1:0][15:0] x8;
  logic [1:0][15:0] x9;
  logic [33:0] s10;
  logic [1:0][15:0] x11;
  logic [37:0] acc12;
  logic [37:0] r13;
  logic [1:0][15:0] x14;
  for (genvar i=0;i<2;i++) always_comb begin x1[i] = 16'((17'(ia[i]) + 17'(ib[i])) >> 1); if ((c[0] & ~c[3])) x1[i] = (ia[i] == ib[i]) ? '1 : ia[i] ^ ib[i]; else if ((c[0] & ~c[3])) x1[i] = x1[i] ^ ib[i]; end
  for (genvar i=0;i<2;i++) assign t4[1+i] = $signed(ia[i]) * $signed(ia[i]);
  for (genvar i=0;i<1;i++) assign t4[i] = t4[2*i+1] + t4[2*i+2];
  assign s2 = t4[0];
  always_ff @(posedge clk) begin if (v) begin acc5 <= c[2] ? 38'(s2) : acc5 + s2; end end
  assign r6 = (acc5 + 38'sd1024) >>> 11;
  always_comb for (int i=0;i<2;i++) if (r6 > 38'sd32767) x3[i] = 16'(38'sd32767); else if (r6 < -38'sd32768) x3[i] = {1'b1,{15{1'b0}}}; else x3[i] = 16'(r6) ^ ia[i];
  m37_7 #(.W(16), .D(3)) ux7 [1:0] (.clk(clk), .en(be), .d(x1), .k(ib), .q(x7));
  for (genvar i=0;i<2;i++) always_comb begin x8[i] = 16'(($signed({1'b0,x1[i]}) - $signed({1'b0,x3[i]})) >>> 1); if (c[0]) x8[i] = 16'(x1[i] >>> x3[i][3:0]); else if ((c > 4'd9)) x8[i] = x8[i] ^ x3[i]; end
  for (genvar i=0;i<2;i++) always_comb begin x9[i] = ia[i] - ib[i]; if (c[1]) x9[i] = ia[i] >> ib[i][3:0]; else if ((c[0] & ~c[3])) x9[i] = x9[i] ^ ib[i]; end
  always_comb begin s10 = '0; for (int i=0;i<2;i++) s10 += 34'(ia[i] * ib[i]); end
  always_ff @(posedge clk) begin acc12 <= (|c[3:1]) ? 38'(s10) : acc12 + s10; end
  assign r13 = (acc12 + 38'd128) >> 8;
  always_comb for (int i=0;i<2;i++) if (r13 > 38'd65535) x11[i] = 16'(38'd65535); else x11[i] = 16'(r13) ^ ia[i];
  m37_14 #(.W(16), .D(2)) ux14 [1:0] (.clk(clk), .en(be), .d(ia), .k(x9), .q(x14));
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x7;
  assign o3 = x8;
  assign o4 = x9;
  assign o5 = x11;
  assign o6 = x14;
endmodule
