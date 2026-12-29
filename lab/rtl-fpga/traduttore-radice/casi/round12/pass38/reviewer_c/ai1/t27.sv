module m27_7 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t27(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][11:0] ia, ib, output logic [95:0] o0, output logic [95:0] o1, output logic [95:0] o2, output logic [95:0] o3);
  logic [7:0][11:0] x1;
  logic [7:0][11:0] x2;
  logic [7:0][11:0] x3;
  logic gck4;
  logic lat5;
  logic [7:0][11:0] x6;
  logic [7:0][11:0] x7;
  for (genvar i=0;i<8;i++) always_comb begin x1[i] = ^ia[i] ? ia[i] : ~ia[i]; if ((c[0] & ~c[3])) x1[i] = ($signed(ia[i]) > $signed(ia[i])) ? ia[i] : ia[i]; else if (c[0]) x1[i] = x1[i] ^ ia[i]; end
  always_latch if (!clk) lat5 = v & (|c[3:1]) | c[3];
  assign gck4 = clk & lat5;
  always_ff @(posedge gck4) if (!rst_n) begin x3 <= '0; end else begin x3 <= ib; end
  assign x6 = 96'({x3,ia} >> (ia[0][2:0] * 12));
  for (genvar i=0;i<8;i++) begin : gx7 m27_7 #(.D(2), .T(logic signed [11:0])) u (.clk, .en(v), .d(x6[i]), .k(x1[7-i]), .q(x7[i])); end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
  assign o3 = x7;
endmodule
