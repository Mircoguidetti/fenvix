module m1005_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1005(input logic clk, rst_n, v, input logic [3:0] c, input logic [6:0] be, input logic [6:0][32:0] ia, ib, output logic [230:0] o0, output logic [230:0] o1, output logic [230:0] o2, output logic [230:0] o3, output logic [230:0] o4, output logic [230:0] o5, output logic [230:0] o6);
  logic [6:0][32:0] x1;
  logic [230:0] m2 [4];
  logic [1:0] wa3;
  logic [1:0] ra4;
  logic [6:0][32:0] x5;
  logic [6:0][32:0] x6;
  logic [6:0][32:0] x7;
  logic [6:0][32:0] x8;
  logic [6:0][32:0] x9;
  logic [6:0][32:0] x10;
  logic [6:0][32:0] x11;
  logic [6:0] ptr12;
  logic [6:0] gnt13;
  for (genvar i=0;i<7;i++) begin : gx1 m1005_1 #(.D(2), .T(logic [32:0])) u (.clk, .en(v), .d(ia[i]), .k(ia[6-i]), .q(x1[i])); end
  assign wa3 = 2'(c); assign ra4 = 2'(be ^ {7{v}});
  always_ff @(posedge clk) if (v) m2[wa3] <= x1 ^ ib;
  always_ff @(posedge clk) x5 <= m2[ra4];
  always_comb for (int i=0;i<7;i++) begin unique case (c[1:0]) 2'd0: x6[i] = 33'((34'(x5[i]) + 34'(ia[i])) >> 1); 2'd1: x6[i] = 33'(($signed({1'b0,x5[i]}) - $signed({1'b0,ia[i]})) >>> 1); 2'd2: x6[i] = x5[i] - ia[i]; default: x6[i] = (x5[i] & ia[i]) | (~x5[i] & ia[i]); endcase end
  for (genvar i=0;i<7;i++) begin : gx7 always_ff @(posedge clk) begin if (be[i]) begin x7[i] <= x5[i] + 33'(i); end end end
  always_ff @(posedge clk) begin if ((c > 4'd9)) begin x9 <= x5; end end
  always_ff @(posedge clk) begin if (v) begin for (int i=0;i<7;i++) if (be[i]) x10[i] <= ib[i]; end end
  always_comb begin gnt13 = '0; for (int i=0;i<7;i++) if (be[i] && !(|gnt13)) gnt13[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt13) ptr12 <= ~((gnt13 - 1'b1) | gnt13); end
  always_comb begin x11 = '0; for (int i=0;i<7;i++) x11[6] |= x6[i] & {33{gnt13[i]}}; x11[1] ^= 33'(gnt13); end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x7;
  assign o4 = x9;
  assign o5 = x10;
  assign o6 = x11;
endmodule
