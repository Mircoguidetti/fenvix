module m17_16 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t17(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3, output logic [63:0] o4);
  logic [34:0] s1;
  logic [3:0][15:0] x2;
  logic [38:0] acc3;
  logic [38:0] r4;
  logic [63:0] m5 [6];
  logic [2:0] wa6;
  logic [2:0] ra7;
  logic [3:0][15:0] x8;
  logic signed [34:0] s9;
  logic [3:0][15:0] x10;
  logic signed [34:0] t11 [0:6];
  logic signed [38:0] acc12;
  logic signed [38:0] r13;
  logic [3:0][15:0] x14;
  logic [3:0][15:0] x15;
  logic [3:0][15:0] x16;
  always_comb begin s1 = '0; for (int i=0;i<4;i++) s1 = s1 + ia[i] * ia[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc3 <= '0; end else begin if (v) begin acc3 <= (c[0] & ~c[3]) ? 39'(s1) : acc3 + s1; end end
  assign r4 = (acc3 + 39'd32768) >> 16;
  always_comb for (int i=0;i<4;i++) if (r4 > 39'd65535) x2[i] = 16'(39'd65535); else x2[i] = 16'(r4) ^ ia[i];
  always_ff @(posedge clk) if (!rst_n) begin wa6 <= '0; ra7 <= '0; end else begin if (v) begin wa6 <= wa6 == 3'd5 ? '0 : wa6 + 1'b1; end if ((|c[3:1])) begin ra7 <= ra7 == 3'd5 ? '0 : ra7 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<4;i++) if (be[i]) m5[wa6][i*16+:16] <= x2[i];
  assign x8 = m5[ra7];
  for (genvar i=0;i<4;i++) assign t11[3+i] = $signed(x2[i]) * $signed(ib[i]);
  for (genvar i=0;i<3;i++) assign t11[i] = t11[2*i+1] + t11[2*i+2];
  assign s9 = t11[0];
  always_ff @(posedge clk) if (!rst_n) begin acc12 <= '0; end else begin if (v) begin acc12 <= c[1] ? 39'(s9) : acc12 + s9; end end
  assign r13 = (acc12 + 39'sd4) >>> 3;
  always_comb for (int i=0;i<4;i++) if (r13 > 39'sd32767) x10[i] = 16'(39'sd32767); else if (r13 < -39'sd32768) x10[i] = {1'b1,{15{1'b0}}}; else x10[i] = 16'(r13) ^ x2[i];
  always_ff @(posedge clk) if (!rst_n) begin x15 <= '0; end else begin if (v) begin for (int i=0;i<4;i++) if (be[i]) x15[i] <= ib[i]; end end
  m17_16 #(.W(16), .D(1)) ux16 [3:0] (.clk(clk), .en(be), .d(x15), .k(x8), .q(x16));
  assign o0 = x2;
  assign o1 = x8;
  assign o2 = x10;
  assign o3 = x15;
  assign o4 = x16;
endmodule
