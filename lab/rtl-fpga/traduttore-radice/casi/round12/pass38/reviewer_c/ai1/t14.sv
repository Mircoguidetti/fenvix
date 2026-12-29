module m14_6 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m14_12 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t14(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][3:0] ia, ib, output logic [19:0] o0, output logic [19:0] o1, output logic [19:0] o2, output logic [19:0] o3, output logic [19:0] o4, output logic [19:0] o5, output logic [19:0] o6);
  logic [4:0][3:0] x1;
  logic gck2;
  logic lat3;
  logic [4:0][3:0] x4;
  logic [4:0][3:0] x5;
  logic [4:0][3:0] x6;
  logic [15:0][19:0] m7;
  logic [3:0] wa8;
  logic [3:0] ra9;
  logic [4:0][3:0] x10;
  logic [4:0][3:0] x11;
  logic [4:0][3:0] x12;
  logic [4:0][3:0] x13;
  typedef struct packed {logic [2:0] i; logic [3:0] d; logic v;} ty_14;
  ty_14 st15 [5];
  always_latch if (!clk) lat3 = v & c[2] | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2) begin x1 <= ia; end
  always_ff @(posedge clk) begin if (v) begin for (int i=0;i<5;i++) if (be[i]) x5[i] <= x1[i]; end end
  for (genvar i=0;i<5;i++) begin : gx6 m14_6 #(.D(2), .T(logic [3:0])) u (.clk, .en(v), .d(x5[i]), .k(ia[4-i]), .q(x6[i])); end
  assign wa8 = 4'(c); assign ra9 = 4'(be ^ {5{v}});
  always_ff @(posedge clk) if (v) m7[wa8] <= x1 ^ ib;
  always_ff @(posedge clk) x10 <= m7[ra9];
  function automatic logic [2:0] lz11(input logic [3:0] x); logic [2:0] r; r = 3'd4; for (int i=0;i<4;i++) if (x[i]) r = 3'(3-i); return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx11 logic [2:0] n; assign n = lz11(ib[i]); always_comb begin x11[i] = ib[i] << n; x11[i][2:0] = x11[i][2:0] ^ n[2:0]; end end
  m14_12 #(.W(4), .D(1)) ux12 [4:0] (.clk(clk), .en(be), .d(x10), .k(x10), .q(x12));
  for (genvar i=0;i<5;i++) assign st15[i] = '{i:3'(4-i), d:x5[i], v:be[i]};
  always_comb begin x13 = x11; for (int i=0;i<5;i++) if (st15[i].v) x13[st15[i].i] = st15[i].d; end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x10;
  assign o4 = x11;
  assign o5 = x12;
  assign o6 = x13;
endmodule
