module m144_2 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t144(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][11:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3);
  logic [1:0][11:0] x1;
  logic [1:0][11:0] x2;
  logic [1:0][11:0] x3;
  logic gck4;
  logic lat5;
  logic [1:0][11:0] x6;
  assign x1 = {<<12{ia}};
  for (genvar i=0;i<2;i++) begin : gx2 m144_2 #(.D(1), .T(logic signed [11:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[1-i]), .q(x2[i])); end
  always_latch if (!clk) lat5 = v & c[2] | c[3];
  assign gck4 = clk & lat5;
  always_ff @(posedge gck4) if (!rst_n) begin x3 <= '0; end else begin x3 <= x1; end
  for (genvar i=0;i<2;i++) always_comb begin x6[i] = (x2[i] & x2[i]) | (~x2[i] & x2[i]); if ((c[0] & ~c[3])) x6[i] = 12'(24'($signed(x2[i])) * 24'($signed(x2[i])) >>> 10); else if (c[0]) x6[i] = x6[i] ^ x2[i]; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x6;
endmodule
