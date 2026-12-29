module m125_5 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t125(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3);
  logic [23:0] m1 [12];
  logic [3:0] wa2;
  logic [3:0] ra3;
  logic [2:0][7:0] x4;
  logic [2:0][7:0] x5;
  logic [18:0] s6;
  logic [2:0][7:0] x7;
  logic [18:0] t8 [0:4];
  logic [22:0] acc9;
  logic [22:0] r10;
  logic [2:0][7:0] x11;
  typedef struct packed {logic [1:0] i; logic [7:0] d; logic v;} ty_12;
  ty_12 st13 [3];
  assign wa2 = 4'(c); assign ra3 = 4'(be ^ {3{v}});
  always_ff @(posedge clk) if (v && wa2 < 12) for (int i=0;i<3;i++) if (be[i]) m1[wa2][i*8+:8] <= ib[i];
  assign x4 = (v && wa2 == ra3) ? ia : m1[ra3];
  for (genvar i=0;i<3;i++) begin : gx5 m125_5 #(.D(2), .T(logic signed [7:0])) u (.clk, .en(v), .d(ia[i]), .k(x4[2-i]), .q(x5[i])); end
  for (genvar i=0;i<3;i++) assign t8[2+i] = x5[i] * ia[i];
  for (genvar i=0;i<2;i++) assign t8[i] = t8[2*i+1] + t8[2*i+2];
  assign s6 = t8[0];
  always_ff @(posedge clk) begin if (v) begin acc9 <= c[0] ? 23'(s6) : acc9 + s6; end end
  assign r10 = (acc9 + 23'd128) >> 8;
  always_comb for (int i=0;i<3;i++) if (r10 > 23'd255) x7[i] = 8'(23'd255); else x7[i] = 8'(r10) ^ x5[i];
  for (genvar i=0;i<3;i++) assign st13[i] = '{i:2'(2-i), d:x4[i], v:be[i]};
  always_comb begin x11 = x7; for (int i=0;i<3;i++) if (st13[i].v) x11[st13[i].i] = st13[i].d; end
  assign o0 = x4;
  assign o1 = x5;
  assign o2 = x7;
  assign o3 = x11;
endmodule
