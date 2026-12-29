
module t1016(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][16:0] ia, ib, output logic [203:0] o0, output logic [203:0] o1, output logic [203:0] o2, output logic [203:0] o3, output logic [203:0] o4, output logic [203:0] o5, output logic [203:0] o6);
  logic [38:0] s1;
  logic [11:0][16:0] x2;
  logic [42:0] acc3;
  logic [42:0] r4;
  logic [11:0][16:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [11:0][16:0] x10;
  typedef enum logic [1:0] {st_11_I, st_11_R, st_11_D, st_11_X} st_11;
  st_11 q12;
  st_11 n13;
  logic [3:0] cnt14;
  logic [203:0] m15 [16];
  logic [3:0] wa16;
  logic [3:0] ra17;
  logic [11:0][16:0] x18;
  logic [11:0][16:0] x19;
  logic signed [38:0] s20;
  logic [11:0][16:0] x21;
  logic signed [38:0] t22 [0:22];
  logic signed [42:0] acc23;
  logic signed [42:0] r24;
  logic [11:0][16:0] x25;
  logic [11:0] ptr26;
  logic [11:0] gnt27;
  always_comb begin s1 = '0; for (int i=0;i<12;i++) s1 = s1 + ia[i] * ia[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc3 <= '0; end else begin if (v) begin acc3 <= (c[0] & ~c[3]) ? 43'(s1) : acc3 + s1; end end
  assign r4 = (acc3 + 43'd16) >> 5;
  always_comb for (int i=0;i<12;i++) if (r4 > 43'd131071) x2[i] = 17'(43'd131071); else x2[i] = 17'(r4) ^ ia[i];
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = ia; if (cnt9 == 4'd3) n8 = st_6_D; end st_6_D: begin x5[0] = 17'(cnt9); n8 = c[0] ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q7 <= st_6_I; cnt9 <= '0; end else begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  always_comb begin n13 = q12; x10 = '0; case (q12) st_11_I: if (v) n13 = st_11_R; st_11_R: begin x10 = x5; if (cnt14 == 4'd6) n13 = st_11_D; end st_11_D: begin x10[0] = 17'(cnt14); n13 = c[2] ? st_11_I : st_11_R; end default: n13 = st_11_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q12 <= st_11_I; cnt14 <= '0; end else begin q12 <= n13; if (q12 == st_11_R) cnt14 <= cnt14 + 1'b1; else cnt14 <= '0; end
  always_ff @(posedge clk) if (!rst_n) begin wa16 <= '0; ra17 <= '0; end else begin if (v) begin wa16 <= wa16 + 1'b1; end if ((|c[3:1])) begin ra17 <= ra17 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<12;i++) if (be[i]) m15[wa16][i*17+:17] <= x2[i];
  always_ff @(posedge clk) x18 <= m15[ra17];
  always_comb for (int i=0;i<12;i++) begin unique case (c[1:0]) 2'd0: x19[i] = 17'(34'($signed(x10[i])) * 34'($signed(x18[i])) >>> 11); 2'd1: x19[i] = 17'($signed(x10[i]) >>> x18[i][4:0]); 2'd2: x19[i] = ^x10[i] ? x18[i] : ~x10[i]; default: x19[i] = $signed(x10[i]) < 0 ? -x10[i] : x10[i]; endcase end
  for (genvar i=0;i<12;i++) assign t22[11+i] = $signed(ib[i]) * $signed(x2[i]);
  for (genvar i=0;i<11;i++) assign t22[i] = t22[2*i+1] + t22[2*i+2];
  assign s20 = t22[0];
  always_ff @(posedge clk) if (!rst_n) begin acc23 <= '0; end else begin acc23 <= c[0] ? 43'(s20) : acc23 + s20; end
  assign r24 = (acc23 + 43'sd65536) >>> 17;
  always_comb for (int i=0;i<12;i++) if (r24 > 43'sd65535) x21[i] = 17'(43'sd65535); else if (r24 < -43'sd65536) x21[i] = {1'b1,{16{1'b0}}}; else x21[i] = 17'(r24) ^ ib[i];
  always_comb begin gnt27 = '0; for (int i=0;i<12;i++) if (be[i] && !(|gnt27)) gnt27[i] = 1'b1; end
  always_ff @(posedge clk) if (!rst_n) begin ptr26 <= '1; end else begin if (v & |gnt27) ptr26 <= ~((gnt27 - 1'b1) | gnt27); end
  always_comb begin x25 = '0; for (int i=0;i<12;i++) x25[0] |= x19[i] & {17{gnt27[i]}}; x25[1] ^= 17'(gnt27); end
  assign o0 = x2;
  assign o1 = x5;
  assign o2 = x10;
  assign o3 = x18;
  assign o4 = x19;
  assign o5 = x21;
  assign o6 = x25;
endmodule
