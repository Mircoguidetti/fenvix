module m1031_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1031(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][2:0] ia, ib, output logic [5:0] o0, output logic [5:0] o1, output logic [5:0] o2, output logic [5:0] o3, output logic [5:0] o4);
  logic [1:0][2:0] x1;
  logic signed [7:0] s2;
  logic [1:0][2:0] x3;
  logic signed [7:0] t4 [0:2];
  logic signed [11:0] acc5;
  logic signed [11:0] r6;
  logic [1:0][2:0] x7;
  logic [1:0][2:0] x8;
  logic [7:0] s9;
  logic [1:0][2:0] x10;
  logic [7:0] t11 [0:2];
  logic [11:0] acc12;
  logic [11:0] r13;
  logic [1:0][2:0] x14;
  for (genvar i=0;i<2;i++) begin : gx1 m1031_1 #(.D(2), .T(logic signed [2:0])) u (.clk, .en(v), .d(ia[i]), .k(ib[1-i]), .q(x1[i])); end
  for (genvar i=0;i<2;i++) assign t4[1+i] = $signed(ia[i]) * $signed(ib[i]);
  for (genvar i=0;i<1;i++) assign t4[i] = t4[2*i+1] + t4[2*i+2];
  assign s2 = t4[0];
  always_ff @(posedge clk) if (!rst_n) begin acc5 <= '0; end else begin acc5 <= (|c[3:1]) ? 12'(s2) : acc5 + s2; end
  assign r6 = (acc5 + 12'sd1) >>> 1;
  always_comb for (int i=0;i<2;i++) if (r6 > 12'sd3) x3[i] = 3'(12'sd3); else if (r6 < -12'sd4) x3[i] = {1'b1,{2{1'b0}}}; else x3[i] = 3'(r6) ^ ia[i];
  always_ff @(posedge clk) if (!rst_n) begin x8 <= '0; end else begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x8[i] <= ib[i]; end end
  for (genvar i=0;i<2;i++) assign t11[1+i] = x3[i] * x8[i];
  for (genvar i=0;i<1;i++) assign t11[i] = t11[2*i+1] + t11[2*i+2];
  assign s9 = t11[0];
  always_ff @(posedge clk) if (!rst_n) begin acc12 <= '0; end else begin if (v) begin acc12 <= c[1] ? 12'(s9) : acc12 + s9; end end
  assign r13 = (acc12 + 12'd2) >> 2;
  always_comb for (int i=0;i<2;i++) if (r13 > 12'd7) x10[i] = 3'(12'd7); else x10[i] = 3'(r13) ^ x3[i];
  always_ff @(posedge clk) if (!rst_n) begin x14 <= '0; end else begin for (int i=0;i<2;i++) if (be[i]) x14[i] <= x1[i]; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x8;
  assign o3 = x10;
  assign o4 = x14;
endmodule
