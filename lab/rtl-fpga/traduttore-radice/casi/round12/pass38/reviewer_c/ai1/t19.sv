
module t19(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][3:0] ia, ib, output logic [19:0] o0, output logic [19:0] o1, output logic [19:0] o2, output logic [19:0] o3, output logic [19:0] o4, output logic [19:0] o5);
  logic [19:0] m1 [12];
  logic [3:0] wa2;
  logic [3:0] ra3;
  logic [4:0][3:0] x4;
  logic [19:0] m5 [12];
  logic [3:0] wa6;
  logic [3:0] ra7;
  logic [4:0][3:0] x8;
  logic [4:0][3:0] x9;
  logic [4:0] ptr10;
  logic [4:0] gnt11;
  logic [4:0][3:0] x12;
  logic [4:0][3:0] x13;
  typedef enum logic [1:0] {st_14_I, st_14_R, st_14_D, st_14_X} st_14;
  st_14 q15;
  st_14 n16;
  logic [3:0] cnt17;
  logic [4:0][3:0] x18;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa2 <= '0; ra3 <= '0; end else begin if (v) begin wa2 <= wa2 == 4'd11 ? '0 : wa2 + 1'b1; end if (c[2]) begin ra3 <= ra3 == 4'd11 ? '0 : ra3 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<5;i++) if (be[i]) m1[wa2][i*4+:4] <= ia[i];
  assign x4 = m1[ra3];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa6 <= '0; ra7 <= '0; end else begin if (v) begin wa6 <= wa6 == 4'd11 ? '0 : wa6 + 1'b1; end if (c[0]) begin ra7 <= ra7 == 4'd11 ? '0 : ra7 + 1'b1; end end
  always_ff @(posedge clk) if (v) m5[wa6] <= x4 ^ ia;
  always_ff @(posedge clk) x8 <= m5[ra7];
  always_comb begin automatic logic d = 1'b0; gnt11 = '0; for (int j=0;j<10;j++) if (!d && be[j%5] && (j >= 5 || ptr10[j%5])) begin gnt11[j%5] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr10 <= '1; end else begin if (v & |gnt11) ptr10 <= ~((gnt11 - 1'b1) | gnt11); end
  always_comb begin x9 = '0; for (int i=0;i<5;i++) x9[0] |= ia[i] & {4{gnt11[i]}}; x9[1] ^= 4'(gnt11); end
  always_comb for (int i=0;i<5;i++) begin unique case (c[1:0]) 2'd0: x12[i] = ^x8[i] ? x4[i] : ~x8[i]; 2'd1: x12[i] = (x8[i] & x4[i]) | (~x8[i] & x4[i]); 2'd2: x12[i] = 4'(($signed({1'b0,x8[i]}) - $signed({1'b0,x4[i]})) >>> 1); default: x12[i] = x8[i] >> x4[i][1:0]; endcase end
  always_comb begin n16 = q15; x13 = '0; case (q15) st_14_I: if (v) n16 = st_14_R; st_14_R: begin x13 = x12; if (cnt17 == 4'd3) n16 = st_14_D; end st_14_D: begin x13[0] = 4'(cnt17); n16 = (c > 4'd9) ? st_14_I : st_14_R; end default: n16 = st_14_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q15 <= st_14_I; cnt17 <= '0; end else begin q15 <= n16; if (q15 == st_14_R) cnt17 <= cnt17 + 1'b1; else cnt17 <= '0; end
  assign x18 = 20'({ia,x12} >> (x12[0][2:0] * 4));
  assign o0 = x4;
  assign o1 = x8;
  assign o2 = x9;
  assign o3 = x12;
  assign o4 = x13;
  assign o5 = x18;
endmodule
