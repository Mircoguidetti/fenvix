module m1030_4 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1030(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [6:0] be, input logic [6:0][2:0] ia, ib, output logic [20:0] o0, output logic [20:0] o1, output logic [20:0] o2, output logic [20:0] o3);
  logic [6:0][2:0] x1;
  logic [6:0] ptr2;
  logic [6:0] gnt3;
  logic [6:0][2:0] x4;
  logic [6:0][2:0] x5;
  logic gck6;
  logic lat7;
  logic [6:0][2:0] x8;
  always_comb begin automatic logic d = 1'b0; gnt3 = '0; for (int j=0;j<14;j++) if (!d && be[j%7] && (j >= 7 || ptr2[j%7])) begin gnt3[j%7] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<7;i++) x1[6] |= ib[i] & {3{gnt3[i]}}; x1[1] ^= 3'(gnt3); end
  for (genvar i=0;i<7;i++) begin : gx4 m1030_4 #(.D(1), .T(logic [2:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[6-i]), .q(x4[i])); end
  always_latch if (!clk) lat7 = v & c[2] | c[3];
  assign gck6 = clk & lat7;
  always_ff @(posedge gck6) begin x5 <= x4; end
  always_comb for (int i=0;i<7;i++) x8[i] = ib[(i + x4[0][2:0]) % 7];
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x8;
endmodule
