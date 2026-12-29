module m1014_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1014(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][2:0] ia, ib, output logic [8:0] o0, output logic [8:0] o1, output logic [8:0] o2, output logic [8:0] o3, output logic [8:0] o4, output logic [8:0] o5);
  logic [2:0][2:0] x1;
  logic [2:0][2:0] x2;
  logic [2:0][2:0] x3;
  logic [2:0][2:0] x4;
  logic [8:0] s5;
  logic [2:0][2:0] x6;
  logic [8:0] t7 [0:4];
  logic [12:0] acc8;
  logic [12:0] r9;
  logic [2:0][2:0] x10;
  for (genvar i=0;i<3;i++) begin : gx1 m1014_1 #(.D(2), .T(logic signed [2:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[2-i]), .q(x1[i])); end
  for (genvar i=0;i<3;i++) always_comb begin x2[i] = ia[i] >> ib[i][1:0]; if ((|c[3:1])) x2[i] = 3'(ia[i] >>> ib[i][1:0]); else if ((|c[3:1])) x2[i] = x2[i] ^ ib[i]; end
  for (genvar i=0;i<3;i++) begin : gx3 always_ff @(posedge clk) if (!rst_n) begin x3[i] <= 3'(i); end else begin if (be[i]) begin x3[i] <= x1[i] + 3'(i); end end end
  for (genvar i=0;i<3;i++) always_comb begin x4[i] = 3'($countones(ib[i])) + x3[i]; if ((|c[3:1])) x4[i] = ib[i] - x3[i]; else if ((|c[3:1])) x4[i] = x4[i] ^ x3[i]; end
  for (genvar i=0;i<3;i++) assign t7[2+i] = ia[i] * x3[i];
  for (genvar i=0;i<2;i++) assign t7[i] = t7[2*i+1] + t7[2*i+2];
  assign s5 = t7[0];
  always_ff @(posedge clk) if (!rst_n) begin acc8 <= '0; end else begin acc8 <= (|c[3:1]) ? 13'(s5) : acc8 + s5; end
  assign r9 = (acc8 ) >> 0;
  always_comb for (int i=0;i<3;i++) if (r9 > 13'd7) x6[i] = 3'(13'd7); else x6[i] = 3'(r9) ^ ia[i];
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x10[i] = (x3[i] == x2[i]) ? '1 : x3[i] ^ x2[i]; 2'd1: x10[i] = ^x3[i] ? x2[i] : ~x3[i]; 2'd2: x10[i] = 3'(($signed({1'b0,x3[i]}) - $signed({1'b0,x2[i]})) >>> 1); default: x10[i] = x3[i][2] ^ x2[i][0] ? {x3[i][1:0], x2[i][2]} : x2[i]; endcase end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x6;
  assign o5 = x10;
endmodule
