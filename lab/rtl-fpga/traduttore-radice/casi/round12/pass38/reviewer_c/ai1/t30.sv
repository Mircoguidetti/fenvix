module m30_3 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m30_4 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t30(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3);
  logic [3:0][15:0] x1;
  logic [3:0][15:0] x2;
  logic [3:0][15:0] x3;
  logic [3:0][15:0] x4;
  always_ff @(posedge clk) begin for (int i=0;i<4;i++) if (be[i]) x1[i] <= ia[i]; end
  for (genvar i=0;i<4;i++) always_comb begin x2[i] = ia[i] + ia[i]; if ((|c[3:1])) x2[i] = ia[i] - ia[i]; else if ((c[0] & ~c[3])) x2[i] = x2[i] ^ ia[i]; end
  for (genvar i=0;i<4;i++) begin : gx3 m30_3 #(.D(1), .T(logic signed [15:0])) u (.clk, .en(v), .d(x2[i]), .k(ib[3-i]), .q(x3[i])); end
  for (genvar i=0;i<4;i++) begin : gx4 m30_4 #(.D(3), .T(logic signed [15:0])) u (.clk, .en(v), .d(ib[i]), .k(x2[3-i]), .q(x4[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
endmodule
