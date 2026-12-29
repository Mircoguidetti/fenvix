module m35_7 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t35(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3);
  logic [3:0][15:0] x1;
  logic [3:0][15:0] x2;
  typedef enum logic [1:0] {st_3_I, st_3_R, st_3_D, st_3_X} st_3;
  st_3 q4;
  st_3 n5;
  logic [3:0] cnt6;
  logic [3:0][15:0] x7;
  logic [3:0][15:0] x8;
  for (genvar i=0;i<4;i++) begin : gx1 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x1[i] <= 16'(i); end else begin if (be[i]) begin x1[i] <= ib[i] + 16'(i); end end end
  always_comb begin n5 = q4; x2 = '0; case (q4) st_3_I: if (v) n5 = st_3_R; st_3_R: begin x2 = ia; if (cnt6 == 4'd9) n5 = st_3_D; end st_3_D: begin x2[0] = 16'(cnt6); n5 = c[2] ? st_3_I : st_3_R; end default: n5 = st_3_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q4 <= st_3_I; cnt6 <= '0; end else begin q4 <= n5; if (q4 == st_3_R) cnt6 <= cnt6 + 1'b1; else cnt6 <= '0; end
  for (genvar i=0;i<4;i++) begin : gx7 m35_7 #(.D(2), .T(logic [15:0])) u (.clk, .en(v), .d(x2[i]), .k(x2[3-i]), .q(x7[i])); end
  for (genvar i=0;i<4;i++) begin : gx8 assign x8[i] = c[2] ? x2[i][15] ^ x7[i][0] ? {x2[i][14:0], x7[i][15]} : x7[i] : (c[0] ? x2[i] + x7[i] : (x2[i] == x7[i]) ? '1 : x2[i] ^ x7[i]); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x7;
  assign o3 = x8;
endmodule
