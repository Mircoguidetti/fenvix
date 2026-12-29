module m1024_11 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1024(input logic clk, rst_n, v, input logic [3:0] c, input logic [6:0] be, input logic [6:0][2:0] ia, ib, output logic [20:0] o0, output logic [20:0] o1, output logic [20:0] o2, output logic [20:0] o3, output logic [20:0] o4, output logic [20:0] o5, output logic [20:0] o6);
  logic [6:0][2:0] x1;
  logic [6:0][2:0] x2;
  logic [6:0][2:0] x3;
  logic [6:0] ptr4;
  logic [6:0] gnt5;
  logic [6:0][2:0] x6;
  typedef enum logic [1:0] {st_7_I, st_7_R, st_7_D, st_7_X} st_7;
  st_7 q8;
  st_7 n9;
  logic [3:0] cnt10;
  logic [6:0][2:0] x11;
  logic [9:0] s12;
  logic [6:0][2:0] x13;
  logic [13:0] acc14;
  logic [13:0] r15;
  logic [6:0][2:0] x16;
  logic [6:0] ptr17;
  logic [6:0] gnt18;
  for (genvar i=0;i<7;i++) always_comb begin x1[i] = ^ib[i] ? ia[i] : ~ib[i]; if ((c > 4'd9)) x1[i] = ib[i][2] ^ ia[i][0] ? {ib[i][1:0], ia[i][2]} : ia[i]; else if (c[1]) x1[i] = x1[i] ^ ia[i]; end
  always_comb for (int i=0;i<7;i++) x2[i] = ia[(i + ia[0][2:0]) % 7];
  always_comb begin automatic logic d = 1'b0; gnt5 = '0; for (int j=0;j<14;j++) if (!d && be[j%7] && (j >= 7 || ptr4[j%7])) begin gnt5[j%7] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) if (!rst_n) begin ptr4 <= '1; end else begin if (v & |gnt5) ptr4 <= ~((gnt5 - 1'b1) | gnt5); end
  always_comb begin x3 = '0; for (int i=0;i<7;i++) x3[6] |= ia[i] & {3{gnt5[i]}}; x3[1] ^= 3'(gnt5); end
  always_comb begin n9 = q8; x6 = '0; case (q8) st_7_I: if (v) n9 = st_7_R; st_7_R: begin x6 = x2; if (cnt10 == 4'd1) n9 = st_7_D; end st_7_D: begin x6[0] = 3'(cnt10); n9 = c[0] ? st_7_I : st_7_R; end default: n9 = st_7_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q8 <= st_7_I; cnt10 <= '0; end else begin q8 <= n9; if (q8 == st_7_R) cnt10 <= cnt10 + 1'b1; else cnt10 <= '0; end
  for (genvar i=0;i<7;i++) begin : gx11 m1024_11 #(.D(1), .T(logic signed [2:0])) u (.clk, .en(v), .d(x3[i]), .k(x3[6-i]), .q(x11[i])); end
  always_comb begin s12 = '0; for (int i=0;i<7;i++) s12 = s12 + x11[i] * x11[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc14 <= '0; end else begin acc14 <= c[0] ? 14'(s12) : acc14 + s12; end
  assign r15 = (acc14 ) >> 0;
  always_comb for (int i=0;i<7;i++) if (r15 > 14'd7) x13[i] = 3'(14'd7); else x13[i] = 3'(r15) ^ x11[i];
  always_comb begin automatic logic d = 1'b0; gnt18 = '0; for (int j=0;j<14;j++) if (!d && be[j%7] && (j >= 7 || ptr17[j%7])) begin gnt18[j%7] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) if (!rst_n) begin ptr17 <= '1; end else begin if (v & |gnt18) ptr17 <= ~((gnt18 - 1'b1) | gnt18); end
  always_comb begin x16 = '0; for (int i=0;i<7;i++) x16[0] |= x13[i] & {3{gnt18[i]}}; x16[1] ^= 3'(gnt18); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x6;
  assign o4 = x11;
  assign o5 = x13;
  assign o6 = x16;
endmodule
