module m9_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t9(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][11:0] ia, ib, output logic [59:0] o0, output logic [59:0] o1, output logic [59:0] o2, output logic [59:0] o3);
  logic [4:0][11:0] x1;
  logic [27:0] s2;
  logic [4:0][11:0] x3;
  logic [31:0] acc4;
  logic [31:0] r5;
  logic [4:0][11:0] x6;
  logic [4:0][11:0] x7;
  typedef enum logic [1:0] {st_8_I, st_8_R, st_8_D, st_8_X} st_8;
  st_8 q9;
  st_8 n10;
  logic [3:0] cnt11;
  for (genvar i=0;i<5;i++) begin : gx1 m9_1 #(.D(2), .T(logic [11:0])) u (.clk, .en(v), .d(ia[i]), .k(ia[4-i]), .q(x1[i])); end
  always_comb begin s2 = '0; for (int i=0;i<5;i++) s2 += 28'(x1[i] * ia[i]); end
  always_ff @(posedge clk) if (!rst_n) begin acc4 <= '0; end else begin acc4 <= c[0] ? 32'(s2) : acc4 + s2; end
  assign r5 = (acc4 + 32'd2) >> 2;
  always_comb for (int i=0;i<5;i++) if (r5 > 32'd4095) x3[i] = 12'(32'd4095); else x3[i] = 12'(r5) ^ x1[i];
  function automatic logic [3:0] lz6(input logic [11:0] x); logic [3:0] r; r = '0; for (int i=11;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx6 logic [3:0] n; assign n = lz6(x3[i]); always_comb begin x6[i] = x3[i] << n; x6[i][3:0] = x6[i][3:0] ^ n[3:0]; end end
  always_comb begin n10 = q9; x7 = '0; case (q9) st_8_I: if (v) n10 = st_8_R; st_8_R: begin x7 = x3; if (cnt11 == 4'd7) n10 = st_8_D; end st_8_D: begin x7[0] = 12'(cnt11); n10 = (c > 4'd9) ? st_8_I : st_8_R; end default: n10 = st_8_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q9 <= st_8_I; cnt11 <= '0; end else begin q9 <= n10; if (q9 == st_8_R) cnt11 <= cnt11 + 1'b1; else cnt11 <= '0; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
  assign o3 = x7;
endmodule
