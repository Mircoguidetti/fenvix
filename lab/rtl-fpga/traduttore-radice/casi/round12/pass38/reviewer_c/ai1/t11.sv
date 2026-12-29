module m11_6 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m11_13 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st always_ff @(posedge clk) if (en) s[j+1] <= s[j] ^ d; end assign q = s[D];
endmodule
module t11(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][11:0] ia, ib, output logic [59:0] o0, output logic [59:0] o1, output logic [59:0] o2, output logic [59:0] o3, output logic [59:0] o4, output logic [59:0] o5, output logic [59:0] o6);
  logic [4:0][11:0] x1;
  logic [4:0][11:0] x2;
  logic [4:0] ptr3;
  logic [4:0] gnt4;
  logic [4:0][11:0] x5;
  logic [4:0][11:0] x6;
  logic [4:0][11:0] x7;
  logic gck8;
  logic lat9;
  logic [4:0][11:0] x10;
  logic [4:0] ptr11;
  logic [4:0] gnt12;
  logic [4:0][11:0] x13;
  for (genvar i=0;i<5;i++) begin : gx1 always_ff @(posedge clk) if (!rst_n) begin x1[i] <= 12'(i); end else begin if (be[i]) begin x1[i] <= ib[i] + 12'(i); end end end
  assign gnt4 = |(be & ptr3) ? (be & ptr3) & -(be & ptr3) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr3 <= '1; end else begin if (v & |gnt4) ptr3 <= ~((gnt4 - 1'b1) | gnt4); end
  always_comb begin x2 = '0; for (int i=0;i<5;i++) x2[0] |= x1[i] & {12{gnt4[i]}}; x2[1] ^= 12'(gnt4); end
  always_comb for (int i=0;i<5;i++) begin unique case (c[1:0]) 2'd0: x5[i] = ia[i] - x2[i]; 2'd1: x5[i] = 12'((13'(ia[i]) + 13'(x2[i])) >> 1); 2'd2: x5[i] = ia[i] << x2[i][3:0]; default: x5[i] = (ia[i] & x2[i]) | (~ia[i] & x2[i]); endcase end
  m11_6 #(.W(12), .D(1)) ux6 [4:0] (.clk(clk), .en(be), .d(x5), .k(x1), .q(x6));
  always_latch if (!clk) lat9 = v & c[2] | c[3];
  assign gck8 = clk & lat9;
  always_ff @(posedge gck8) if (!rst_n) begin x7 <= '0; end else begin x7 <= x2; end
  always_comb begin automatic logic d = 1'b0; gnt12 = '0; for (int j=0;j<10;j++) if (!d && be[j%5] && (j >= 5 || ptr11[j%5])) begin gnt12[j%5] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) if (!rst_n) begin ptr11 <= '1; end else begin if (v & |gnt12) ptr11 <= ~((gnt12 - 1'b1) | gnt12); end
  always_comb begin x10 = '0; for (int i=0;i<5;i++) x10[0] |= x7[i] & {12{gnt12[i]}}; x10[1] ^= 12'(gnt12); end
  for (genvar i=0;i<5;i++) begin : gx13 m11_13 #(.D(2), .T(logic [11:0])) u (.clk, .en(v), .d(ib[i]), .k(x5[4-i]), .q(x13[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x5;
  assign o3 = x6;
  assign o4 = x7;
  assign o5 = x10;
  assign o6 = x13;
endmodule
