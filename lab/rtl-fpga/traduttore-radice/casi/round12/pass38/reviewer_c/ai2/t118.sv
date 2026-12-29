module m118_10 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t118(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [3:0][7:0] x3;
  logic [3:0][7:0] x4;
  typedef enum logic [1:0] {st_5_I, st_5_R, st_5_D, st_5_X} st_5;
  st_5 q6;
  st_5 n7;
  logic [3:0] cnt8;
  logic [3:0][7:0] x9;
  logic [3:0][7:0] x10;
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x1[i] = ia[i] >> ia[i][2:0]; 2'd1: x1[i] = 8'($countones(ia[i])) + ia[i]; 2'd2: x1[i] = 8'((9'(ia[i]) + 9'(ia[i])) >> 1); default: x1[i] = 8'(($signed({1'b0,ia[i]}) - $signed({1'b0,ia[i]})) >>> 1); endcase end
  for (genvar i=0;i<4;i++) begin : gx3 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3[i] <= 8'(i); end else begin if (be[i]) begin x3[i] <= ia[i] + 8'(i); end end end
  always_comb begin n7 = q6; x4 = '0; case (q6) st_5_I: if (v) n7 = st_5_R; st_5_R: begin x4 = x1; if (cnt8 == 4'd7) n7 = st_5_D; end st_5_D: begin x4[0] = 8'(cnt8); n7 = c[2] ? st_5_I : st_5_R; end default: n7 = st_5_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q6 <= st_5_I; cnt8 <= '0; end else begin q6 <= n7; if (q6 == st_5_R) cnt8 <= cnt8 + 1'b1; else cnt8 <= '0; end
  for (genvar i=0;i<4;i++) begin : gx9 assign x9[i] = c[2] ? 8'($countones(x1[i])) + x1[i] : ((c > 4'd9) ? x1[i] - x1[i] : (x1[i] & x1[i]) | (~x1[i] & x1[i])); end
  for (genvar i=0;i<4;i++) begin : gx10 m118_10 #(.D(1), .T(logic [7:0])) u (.clk, .en(v), .d(x3[i]), .k(x4[3-i]), .q(x10[i])); end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x9;
  assign o4 = x10;
endmodule
