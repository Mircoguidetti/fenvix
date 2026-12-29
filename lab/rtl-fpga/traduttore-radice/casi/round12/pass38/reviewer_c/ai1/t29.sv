module m29_11 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t29(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][15:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5, output logic [31:0] o6);
  logic [1:0][15:0] x1;
  logic [1:0][15:0] x2;
  typedef struct packed {logic [0:0] i; logic [15:0] d; logic v;} ty_3;
  ty_3 st4 [2];
  logic [1:0][15:0] x5;
  logic [1:0][15:0] x6;
  logic [1:0][15:0] x7;
  logic [1:0][15:0] x8;
  logic gck9;
  logic lat10;
  logic [1:0][15:0] x11;
  logic [1:0][15:0] x12;
  always_ff @(posedge clk) if (!rst_n) begin x1 <= '0; end else begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x1[i] <= ia[i]; end end
  for (genvar i=0;i<2;i++) assign st4[i] = '{i:1'(1-i), d:ia[i], v:be[i]};
  always_comb begin x2 = ia; for (int i=0;i<2;i++) if (st4[i].v) x2[st4[i].i] = st4[i].d; end
  for (genvar i=0;i<2;i++) always_comb begin x5[i] = ($signed(x2[i]) > $signed(ia[i])) ? x2[i] : ia[i]; if ((|c[3:1])) x5[i] = (x2[i] & ia[i]) | (~x2[i] & ia[i]); else if ((c[0] & ~c[3])) x5[i] = x5[i] ^ ia[i]; end
  for (genvar i=0;i<2;i++) begin : gx7 always_ff @(posedge clk) if (!rst_n) begin x7[i] <= 16'(i); end else begin if (be[i]) begin x7[i] <= x5[i] + 16'(i); end end end
  always_latch if (!clk) lat10 = v & (c > 4'd9) | c[3];
  assign gck9 = clk & lat10;
  always_ff @(posedge gck9) if (!rst_n) begin x8 <= '0; end else begin x8 <= x2; end
  for (genvar i=0;i<2;i++) begin : gx11 m29_11 #(.D(2), .T(logic signed [15:0])) u (.clk, .en(v), .d(x8[i]), .k(x7[1-i]), .q(x11[i])); end
  for (genvar i=0;i<2;i++) begin : gx12 always_ff @(posedge clk) if (!rst_n) begin x12[i] <= 16'(i); end else begin if (be[i]) begin x12[i] <= x2[i] + 16'(i); end end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x5;
  assign o3 = x7;
  assign o4 = x8;
  assign o5 = x11;
  assign o6 = x12;
endmodule
