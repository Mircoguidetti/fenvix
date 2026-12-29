module m13_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m13_3 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t13(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [3:0][7:0] x3;
  logic [3:0][7:0] x4;
  logic [3:0][7:0] x5;
  logic gck6;
  logic lat7;
  for (genvar i=0;i<4;i++) begin : gx1 m13_1 #(.D(1), .T(logic [7:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[3-i]), .q(x1[i])); end
  always_ff @(posedge clk) begin x2 <= x1; end
  for (genvar i=0;i<4;i++) begin : gx3 m13_3 #(.D(1), .T(logic [7:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[3-i]), .q(x3[i])); end
  always_latch if (!clk) lat7 = v & c[2] | c[3];
  assign gck6 = clk & lat7;
  always_ff @(posedge gck6) begin x5 <= x3; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x5;
endmodule
