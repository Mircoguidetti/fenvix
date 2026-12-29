module m106_2 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t106(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][11:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3, output logic [23:0] o4, output logic [23:0] o5);
  logic [1:0][11:0] x1;
  logic [1:0][11:0] x2;
  logic signed [25:0] s3;
  logic [1:0][11:0] x4;
  logic signed [29:0] acc5;
  logic signed [29:0] r6;
  logic [1:0][11:0] x7;
  logic [1:0][11:0] x8;
  logic [1:0][11:0] x9;
  logic [1:0] ptr10;
  logic [1:0] gnt11;
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x1[i] = 12'(24'(ia[i]) * 24'(ia[i]) >>> 8); 2'd1: x1[i] = ia[i] << ia[i][3:0]; 2'd2: x1[i] = (ia[i] & ia[i]) | (~ia[i] & ia[i]); default: x1[i] = ia[i][11] ^ ia[i][0] ? {ia[i][10:0], ia[i][11]} : ia[i]; endcase end
  for (genvar i=0;i<2;i++) begin : gx2 m106_2 #(.D(2), .T(logic signed [11:0])) u (.clk, .en(v), .d(x1[i]), .k(x1[1-i]), .q(x2[i])); end
  always_comb begin s3 = '0; for (int i=0;i<2;i++) s3 += 26'($signed(x2[i]) * $signed(x2[i])); end
  always_ff @(posedge clk) begin acc5 <= c[1] ? 30'(s3) : acc5 + s3; end
  assign r6 = (acc5 + 30'sd32) >>> 6;
  always_comb for (int i=0;i<2;i++) if (r6 > 30'sd2047) x4[i] = 12'(30'sd2047); else if (r6 < -30'sd2048) x4[i] = {1'b1,{11{1'b0}}}; else x4[i] = 12'(r6) ^ x2[i];
  for (genvar i=0;i<2;i++) always_comb begin x7[i] = 12'($signed(x1[i]) >>> x2[i][3:0]); if ((c[0] & ~c[3])) x7[i] = ^x1[i] ? x2[i] : ~x1[i]; else if ((c > 4'd9)) x7[i] = x7[i] ^ x2[i]; end
  function automatic logic [3:0] lz8(input logic [11:0] x); logic [3:0] r; r = '0; for (int i=11;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx8 logic [3:0] n; assign n = lz8(ib[i]); always_comb begin x8[i] = ib[i] << n; x8[i][3:0] = x8[i][3:0] ^ n[3:0]; end end
  assign gnt11 = |(be & ptr10) ? (be & ptr10) & -(be & ptr10) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt11) ptr10 <= ~((gnt11 - 1'b1) | gnt11); end
  always_comb begin x9 = '0; for (int i=0;i<2;i++) x9[0] |= x4[i] & {12{gnt11[i]}}; x9[1] ^= 12'(gnt11); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x4;
  assign o3 = x7;
  assign o4 = x8;
  assign o5 = x9;
endmodule
