module m141_6 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t141(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][15:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [1:0][15:0] x1;
  typedef enum logic [1:0] {st_2_I, st_2_R, st_2_D, st_2_X} st_2;
  st_2 q3;
  st_2 n4;
  logic [3:0] cnt5;
  logic [1:0][15:0] x6;
  logic [5:0][31:0] m7;
  logic [2:0] wa8;
  logic [2:0] ra9;
  logic [1:0][15:0] x10;
  logic [1:0][15:0] x11;
  always_comb begin n4 = q3; x1 = '0; case (q3) st_2_I: if (v) n4 = st_2_R; st_2_R: begin x1 = ib; if (cnt5 == 4'd1) n4 = st_2_D; end st_2_D: begin x1[0] = 16'(cnt5); n4 = c[2] ? st_2_I : st_2_R; end default: n4 = st_2_I; endcase end
  always_ff @(posedge clk) begin q3 <= n4; if (q3 == st_2_R) cnt5 <= cnt5 + 1'b1; else cnt5 <= '0; end
  m141_6 #(.W(16), .D(2)) ux6 [1:0] (.clk(clk), .en(be), .d(ib), .k(ia), .q(x6));
  assign wa8 = 3'(c); assign ra9 = 3'(be ^ {2{v}});
  always_ff @(posedge clk) if (v && wa8 < 6) for (int i=0;i<2;i++) if (be[i]) m7[wa8][i*16+:16] <= ib[i];
  assign x10 = (v && wa8 == ra9) ? x1 : m7[ra9];
  always_ff @(posedge clk) begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x11[i] <= ib[i]; end end
  assign o0 = x1;
  assign o1 = x6;
  assign o2 = x10;
  assign o3 = x11;
endmodule
