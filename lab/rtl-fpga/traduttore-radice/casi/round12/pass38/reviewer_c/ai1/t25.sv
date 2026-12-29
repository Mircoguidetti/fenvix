module m25_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t25(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][11:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3, output logic [23:0] o4);
  logic [1:0][11:0] x1;
  logic [1:0][11:0] x2;
  logic [1:0][11:0] x3;
  logic [1:0] ptr4;
  logic [1:0] gnt5;
  logic [1:0][11:0] x6;
  typedef enum logic [1:0] {st_7_I, st_7_R, st_7_D, st_7_X} st_7;
  st_7 q8;
  st_7 n9;
  logic [3:0] cnt10;
  logic [1:0][11:0] x11;
  logic gck12;
  logic lat13;
  for (genvar i=0;i<2;i++) begin : gx1 m25_1 #(.D(1), .T(logic signed [11:0])) u (.clk, .en(v), .d(ib[i]), .k(ia[1-i]), .q(x1[i])); end
  for (genvar i=0;i<2;i++) always_comb begin x2[i] = 12'(($signed({1'b0,ib[i]}) - $signed({1'b0,ia[i]})) >>> 1); if (c[2]) x2[i] = 12'($countones(ib[i])) + ia[i]; else if ((|c[3:1])) x2[i] = x2[i] ^ ia[i]; end
  always_comb begin gnt5 = '0; for (int i=0;i<2;i++) if (be[i] && !(|gnt5)) gnt5[i] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr4 <= '1; end else begin if (v & |gnt5) ptr4 <= ~((gnt5 - 1'b1) | gnt5); end
  always_comb begin x3 = '0; for (int i=0;i<2;i++) x3[0] |= ib[i] & {12{gnt5[i]}}; x3[1] ^= 12'(gnt5); end
  always_comb begin n9 = q8; x6 = '0; case (q8) st_7_I: if (v) n9 = st_7_R; st_7_R: begin x6 = x1; if (cnt10 == 4'd7) n9 = st_7_D; end st_7_D: begin x6[0] = 12'(cnt10); n9 = c[2] ? st_7_I : st_7_R; end default: n9 = st_7_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q8 <= st_7_I; cnt10 <= '0; end else begin q8 <= n9; if (q8 == st_7_R) cnt10 <= cnt10 + 1'b1; else cnt10 <= '0; end
  always_latch if (!clk) lat13 = v & c[0] | c[3];
  assign gck12 = clk & lat13;
  always_ff @(posedge gck12 or negedge rst_n) if (!rst_n) begin x11 <= '0; end else begin x11 <= x6; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x6;
  assign o4 = x11;
endmodule
