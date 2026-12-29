module m1019_5 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1019(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [5:0] be, input logic [5:0][2:0] ia, ib, output logic [17:0] o0, output logic [17:0] o1, output logic [17:0] o2, output logic [17:0] o3);
  logic [5:0][2:0] x1;
  logic [5:0] ptr2;
  logic [5:0] gnt3;
  logic [5:0][2:0] x4;
  logic [5:0][2:0] x5;
  logic [5:0][2:0] x6;
  logic [5:0] ptr7;
  logic [5:0] gnt8;
  always_comb begin automatic logic d = 1'b0; gnt3 = '0; for (int j=0;j<12;j++) if (!d && be[j%6] && (j >= 6 || ptr2[j%6])) begin gnt3[j%6] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<6;i++) x1[5] |= ib[i] & {3{gnt3[i]}}; x1[1] ^= 3'(gnt3); end
  assign x4 = {<<3{ia}};
  for (genvar i=0;i<6;i++) begin : gx5 m1019_5 #(.D(2), .T(logic signed [2:0])) u (.clk, .en(v), .d(x4[i]), .k(ia[5-i]), .q(x5[i])); end
  always_comb begin automatic logic d = 1'b0; gnt8 = '0; for (int j=0;j<12;j++) if (!d && be[j%6] && (j >= 6 || ptr7[j%6])) begin gnt8[j%6] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr7 <= '1; end else begin if (v & |gnt8) ptr7 <= ~((gnt8 - 1'b1) | gnt8); end
  always_comb begin x6 = '0; for (int i=0;i<6;i++) x6[5] |= x1[i] & {3{gnt8[i]}}; x6[1] ^= 3'(gnt8); end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x6;
endmodule
