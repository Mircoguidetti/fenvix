module m119_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t119(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3, output logic [23:0] o4, output logic [23:0] o5, output logic [23:0] o6);
  logic [2:0][7:0] x1;
  logic [2:0][7:0] x2;
  logic [2:0][7:0] x3;
  typedef struct packed {logic [1:0] i; logic [7:0] d; logic v;} ty_4;
  ty_4 st5 [3];
  logic [2:0][7:0] x6;
  logic [2:0][7:0] x7;
  logic [2:0][7:0] x8;
  logic [2:0][7:0] x9;
  logic [2:0][7:0] x10;
  logic [2:0] ptr11;
  logic [2:0] gnt12;
  for (genvar i=0;i<3;i++) begin : gx1 m119_1 #(.D(3), .T(logic signed [7:0])) u (.clk, .en(v), .d(ib[i]), .k(ia[2-i]), .q(x1[i])); end
  always_ff @(posedge clk) begin x2 <= x1; end
  for (genvar i=0;i<3;i++) assign st5[i] = '{i:2'(2-i), d:x1[i], v:be[i]};
  always_comb begin x3 = x2; for (int i=0;i<3;i++) if (st5[i].v) x3[st5[i].i] = st5[i].d; end
  always_ff @(posedge clk) begin x7 <= x1; end
  function automatic logic [3:0] lz8(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx8 logic [3:0] n; assign n = lz8(x7[i]); always_comb begin x8[i] = x7[i] << n; x8[i][3:0] = x8[i][3:0] ^ n[3:0]; end end
  always_comb for (int i=0;i<3;i++) x9[i] = x7[(i + x3[0][1:0]) % 3];
  assign gnt12 = |(be & ptr11) ? (be & ptr11) & -(be & ptr11) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt12) ptr11 <= ~((gnt12 - 1'b1) | gnt12); end
  always_comb begin x10 = '0; for (int i=0;i<3;i++) x10[0] |= x2[i] & {8{gnt12[i]}}; x10[1] ^= 8'(gnt12); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x7;
  assign o4 = x8;
  assign o5 = x9;
  assign o6 = x10;
endmodule
