
module t1013(input logic clk, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][32:0] ia, ib, output logic [197:0] o0, output logic [197:0] o1, output logic [197:0] o2, output logic [197:0] o3);
  logic [5:0][32:0] x1;
  typedef enum logic [1:0] {st_2_I, st_2_R, st_2_D, st_2_X} st_2;
  st_2 q3;
  st_2 n4;
  logic [3:0] cnt5;
  logic [5:0][32:0] x6;
  logic [197:0] m7 [6];
  logic [2:0] wa8;
  logic [2:0] ra9;
  logic [5:0][32:0] x10;
  logic [5:0][32:0] x11;
  logic [5:0][32:0] x12;
  always_comb begin n4 = q3; x1 = '0; case (q3) st_2_I: if (v) n4 = st_2_R; st_2_R: begin x1 = ia; if (cnt5 == 4'd7) n4 = st_2_D; end st_2_D: begin x1[0] = 33'(cnt5); n4 = c[0] ? st_2_I : st_2_R; end default: n4 = st_2_I; endcase end
  always_ff @(posedge clk) begin q3 <= n4; if (q3 == st_2_R) cnt5 <= cnt5 + 1'b1; else cnt5 <= '0; end
  always_comb for (int i=0;i<6;i++) x6[i] = ib[(i + x1[0][2:0]) % 6];
  assign wa8 = 3'(c); assign ra9 = 3'(be ^ {6{v}});
  always_ff @(posedge clk) if (v && wa8 < 6) for (int i=0;i<6;i++) if (be[i]) m7[wa8][i*33+:33] <= ib[i];
  always_ff @(posedge clk) x10 <= m7[ra9];
  for (genvar i=0;i<6;i++) begin : gx12 always_ff @(posedge clk) begin if (be[i]) begin x12[i] <= x6[i] + 33'(i); end end end
  assign o0 = x1;
  assign o1 = x6;
  assign o2 = x10;
  assign o3 = x12;
endmodule
