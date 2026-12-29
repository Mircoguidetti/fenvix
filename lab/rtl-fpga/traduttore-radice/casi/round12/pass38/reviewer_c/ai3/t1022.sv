module m1022_8 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1022(input logic clk, rst_n, v, input logic [3:0] c, input logic [6:0] be, input logic [6:0][6:0] ia, ib, output logic [48:0] o0, output logic [48:0] o1, output logic [48:0] o2, output logic [48:0] o3, output logic [48:0] o4, output logic [48:0] o5);
  logic [6:0][6:0] x1;
  logic [3:0][48:0] m2;
  logic [1:0] wa3;
  logic [1:0] ra4;
  logic [6:0][6:0] x5;
  logic [6:0][6:0] x6;
  logic [6:0][6:0] x7;
  logic [6:0][6:0] x8;
  logic [6:0][6:0] x9;
  typedef enum logic [1:0] {st_10_I, st_10_R, st_10_D, st_10_X} st_10;
  st_10 q11;
  st_10 n12;
  logic [3:0] cnt13;
  logic [48:0] m14 [6];
  logic [2:0] wa15;
  logic [2:0] ra16;
  logic [6:0][6:0] x17;
  function automatic logic [2:0] lz1(input logic [6:0] x); logic [2:0] r; r = '0; for (int i=6;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<7;i++) begin : gx1 logic [2:0] n; assign n = lz1(ia[i]); always_comb begin x1[i] = ia[i] << n; x1[i][2:0] = x1[i][2:0] ^ n[2:0]; end end
  assign wa3 = 2'(c); assign ra4 = 2'(be ^ {7{v}});
  always_ff @(posedge clk) if (v) for (int i=0;i<7;i++) if (be[i]) m2[wa3][i*7+:7] <= ib[i];
  always_ff @(posedge clk) x5 <= m2[ra4];
  always_ff @(posedge clk) begin if ((c[0] & ~c[3])) begin x7 <= x5; end end
  m1022_8 #(.W(7), .D(1)) ux8 [6:0] (.clk(clk), .en(be), .d(x7), .k(x1), .q(x8));
  always_comb begin n12 = q11; x9 = '0; case (q11) st_10_I: if (v) n12 = st_10_R; st_10_R: begin x9 = x8; if (cnt13 == 4'd8) n12 = st_10_D; end st_10_D: begin x9[0] = 7'(cnt13); n12 = (c[0] & ~c[3]) ? st_10_I : st_10_R; end default: n12 = st_10_I; endcase end
  always_ff @(posedge clk) begin q11 <= n12; if (q11 == st_10_R) cnt13 <= cnt13 + 1'b1; else cnt13 <= '0; end
  assign wa15 = 3'(c); assign ra16 = 3'(be ^ {7{v}});
  always_ff @(posedge clk) if (v && wa15 < 6) for (int i=0;i<7;i++) if (be[i]) m14[wa15][i*7+:7] <= x7[i];
  always_ff @(posedge clk) x17 <= m14[ra16];
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x7;
  assign o3 = x8;
  assign o4 = x9;
  assign o5 = x17;
endmodule
