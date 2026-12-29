module m1033_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1033(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][8:0] ia, ib, output logic [107:0] o0, output logic [107:0] o1, output logic [107:0] o2);
  logic [11:0][8:0] x1;
  logic signed [22:0] s2;
  logic [11:0][8:0] x3;
  logic signed [26:0] acc4;
  logic signed [26:0] r5;
  logic [11:0][8:0] x6;
  m1033_1 #(.W(9), .D(1)) ux1 [11:0] (.clk(clk), .en(be), .d(ia), .k(ib), .q(x1));
  always_comb begin s2 = '0; for (int i=0;i<12;i++) s2 += 23'($signed(x1[i]) * $signed(ia[i])); end
  always_ff @(posedge clk) if (!rst_n) begin acc4 <= '0; end else begin if (v) begin acc4 <= (c[0] & ~c[3]) ? 27'(s2) : acc4 + s2; end end
  assign r5 = (acc4 ) >>> 0;
  always_comb for (int i=0;i<12;i++) if (r5 > 27'sd255) x3[i] = 9'(27'sd255); else if (r5 < -27'sd256) x3[i] = {1'b1,{8{1'b0}}}; else x3[i] = 9'(r5) ^ x1[i];
  assign x6 = {<<9{x1}};
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
endmodule
