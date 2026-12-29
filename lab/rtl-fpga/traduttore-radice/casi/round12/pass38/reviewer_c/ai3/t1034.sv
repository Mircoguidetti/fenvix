module m1034_12 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1034(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][2:0] ia, ib, output logic [35:0] o0, output logic [35:0] o1, output logic [35:0] o2, output logic [35:0] o3, output logic [35:0] o4, output logic [35:0] o5);
  logic [11:0][2:0] x1;
  logic [11:0][2:0] x2;
  typedef enum logic [1:0] {st_3_I, st_3_R, st_3_D, st_3_X} st_3;
  st_3 q4;
  st_3 n5;
  logic [3:0] cnt6;
  logic [11:0][2:0] x7;
  logic [11:0] ptr8;
  logic [11:0] gnt9;
  logic [11:0][2:0] x10;
  logic [11:0][2:0] x11;
  logic [11:0][2:0] x12;
  always_comb for (int i=0;i<12;i++) begin unique case (c[1:0]) 2'd0: x1[i] = ib[i] + ib[i]; 2'd1: x1[i] = ($signed(ib[i]) > $signed(ib[i])) ? ib[i] : ib[i]; 2'd2: x1[i] = ib[i][2] ^ ib[i][0] ? {ib[i][1:0], ib[i][2]} : ib[i]; default: x1[i] = ib[i] >> ib[i][1:0]; endcase end
  always_comb begin n5 = q4; x2 = '0; case (q4) st_3_I: if (v) n5 = st_3_R; st_3_R: begin x2 = ia; if (cnt6 == 4'd4) n5 = st_3_D; end st_3_D: begin x2[0] = 3'(cnt6); n5 = (c[0] & ~c[3]) ? st_3_I : st_3_R; end default: n5 = st_3_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q4 <= st_3_I; cnt6 <= '0; end else begin q4 <= n5; if (q4 == st_3_R) cnt6 <= cnt6 + 1'b1; else cnt6 <= '0; end
  assign gnt9 = |(be & ptr8) ? (be & ptr8) & -(be & ptr8) : be & -be;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr8 <= '1; end else begin if (v & |gnt9) ptr8 <= ~((gnt9 - 1'b1) | gnt9); end
  always_comb begin x7 = '0; for (int i=0;i<12;i++) x7[0] |= x1[i] & {3{gnt9[i]}}; x7[1] ^= 3'(gnt9); end
  for (genvar i=0;i<12;i++) begin : gx10 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x10[i] <= 3'(i); end else begin if (be[i]) begin x10[i] <= x2[i] + 3'(i); end end end
  function automatic logic [1:0] lz11(input logic [2:0] x); logic [1:0] r; r = 2'd3; for (int i=0;i<3;i++) if (x[i]) r = 2'(2-i); return r; endfunction
  for (genvar i=0;i<12;i++) begin : gx11 logic [1:0] n; assign n = lz11(x2[i]); always_comb begin x11[i] = x2[i] << n; x11[i][1:0] = x11[i][1:0] ^ n[1:0]; end end
  for (genvar i=0;i<12;i++) begin : gx12 m1034_12 #(.D(1), .T(logic signed [2:0])) u (.clk, .en(v), .d(x1[i]), .k(x7[11-i]), .q(x12[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x7;
  assign o3 = x10;
  assign o4 = x11;
  assign o5 = x12;
endmodule
