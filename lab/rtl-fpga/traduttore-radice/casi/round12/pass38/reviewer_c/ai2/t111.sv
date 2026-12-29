module m111_11 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t111(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5);
  logic [3:0][7:0] x1;
  typedef enum logic [1:0] {st_2_I, st_2_R, st_2_D, st_2_X} st_2;
  st_2 q3;
  st_2 n4;
  logic [3:0] cnt5;
  logic [3:0][7:0] x6;
  logic [3:0][7:0] x7;
  logic [3:0] ptr8;
  logic [3:0] gnt9;
  logic [3:0][7:0] x10;
  logic [3:0][7:0] x11;
  logic [31:0] m12 [16];
  logic [3:0] wa13;
  logic [3:0] ra14;
  logic [3:0][7:0] x15;
  always_comb begin n4 = q3; x1 = '0; case (q3) st_2_I: if (v) n4 = st_2_R; st_2_R: begin x1 = ib; if (cnt5 == 4'd4) n4 = st_2_D; end st_2_D: begin x1[0] = 8'(cnt5); n4 = (c > 4'd9) ? st_2_I : st_2_R; end default: n4 = st_2_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q3 <= st_2_I; cnt5 <= '0; end else begin q3 <= n4; if (q3 == st_2_R) cnt5 <= cnt5 + 1'b1; else cnt5 <= '0; end
  always_comb for (int i=0;i<4;i++) x6[i] = ib[(i + ib[0][1:0]) % 4];
  always_comb begin automatic logic d = 1'b0; gnt9 = '0; for (int j=0;j<8;j++) if (!d && be[j%4] && (j >= 4 || ptr8[j%4])) begin gnt9[j%4] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) if (!rst_n) begin ptr8 <= '1; end else begin if (v & |gnt9) ptr8 <= ~((gnt9 - 1'b1) | gnt9); end
  always_comb begin x7 = '0; for (int i=0;i<4;i++) x7[3] |= ia[i] & {8{gnt9[i]}}; x7[1] ^= 8'(gnt9); end
  assign x10 = {<<8{ia}};
  m111_11 #(.W(8), .D(3)) ux11 [3:0] (.clk(clk), .en(be), .d(ia), .k(x7), .q(x11));
  always_ff @(posedge clk) if (!rst_n) begin wa13 <= '0; ra14 <= '0; end else begin if (v) begin wa13 <= wa13 + 1'b1; end if ((|c[3:1])) begin ra14 <= ra14 + 1'b1; end end
  always_ff @(posedge clk) if (v) m12[wa13] <= x7 ^ ia;
  always_ff @(posedge clk2) x15 <= m12[ra14];
  assign o0 = x1;
  assign o1 = x6;
  assign o2 = x7;
  assign o3 = x10;
  assign o4 = x11;
  assign o5 = x15;
endmodule
