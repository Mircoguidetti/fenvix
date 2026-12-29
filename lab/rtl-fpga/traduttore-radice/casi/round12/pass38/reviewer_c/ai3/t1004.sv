module m1004_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1004(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][23:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4, output logic [47:0] o5, output logic [47:0] o6);
  logic [1:0][23:0] x1;
  logic [7:0][47:0] m2;
  logic [2:0] wa3;
  logic [2:0] ra4;
  logic [1:0][23:0] x5;
  logic signed [49:0] s6;
  logic [1:0][23:0] x7;
  logic signed [53:0] acc8;
  logic signed [53:0] r9;
  logic [1:0][23:0] x10;
  logic [1:0][23:0] x11;
  logic [1:0][23:0] x12;
  logic [1:0][23:0] x13;
  logic [1:0] ptr14;
  logic [1:0] gnt15;
  logic [49:0] s16;
  logic [1:0][23:0] x17;
  logic [53:0] acc18;
  logic [53:0] r19;
  for (genvar i=0;i<2;i++) begin : gx1 m1004_1 #(.D(3), .T(logic [23:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[1-i]), .q(x1[i])); end
  assign wa3 = 3'(c); assign ra4 = 3'(be ^ {2{v}});
  always_ff @(posedge clk) if (v) for (int i=0;i<2;i++) if (be[i]) m2[wa3][i*24+:24] <= ia[i];
  always_ff @(posedge clk) x5 <= m2[ra4];
  always_comb begin s6 = '0; for (int i=0;i<2;i++) s6 += 50'($signed(ib[i]) * $signed(x5[i])); end
  always_ff @(posedge clk) begin acc8 <= (c[0] & ~c[3]) ? 54'(s6) : acc8 + s6; end
  assign r9 = (acc8 + 54'sd16384) >>> 15;
  always_comb for (int i=0;i<2;i++) if (r9 > 54'sd8388607) x7[i] = 24'(54'sd8388607); else if (r9 < -54'sd8388608) x7[i] = {1'b1,{23{1'b0}}}; else x7[i] = 24'(r9) ^ ib[i];
  always_ff @(posedge clk) begin for (int i=0;i<2;i++) if (be[i]) x11[i] <= ib[i]; end
  for (genvar i=0;i<2;i++) begin : gx12 assign x12[i] = (c > 4'd9) ? x5[i][23] ^ ib[i][0] ? {x5[i][22:0], ib[i][23]} : ib[i] : ((c[0] & ~c[3]) ? ^x5[i] ? ib[i] : ~x5[i] : x5[i] << ib[i][4:0]); end
  always_comb begin gnt15 = '0; for (int i=0;i<2;i++) if (be[i] && !(|gnt15)) gnt15[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt15) ptr14 <= ~((gnt15 - 1'b1) | gnt15); end
  always_comb begin x13 = '0; for (int i=0;i<2;i++) x13[0] |= x12[i] & {24{gnt15[i]}}; x13[1] ^= 24'(gnt15); end
  always_comb begin s16 = '0; for (int i=0;i<2;i++) s16 += 50'(x7[i] * x13[i]); end
  always_ff @(posedge clk) begin if (v) begin acc18 <= (|c[3:1]) ? 54'(s16) : acc18 + s16; end end
  assign r19 = (acc18 + 54'd65536) >> 17;
  always_comb for (int i=0;i<2;i++) if (r19 > 54'd16777215) x17[i] = 24'(54'd16777215); else x17[i] = 24'(r19) ^ x7[i];
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x7;
  assign o3 = x11;
  assign o4 = x12;
  assign o5 = x13;
  assign o6 = x17;
endmodule
