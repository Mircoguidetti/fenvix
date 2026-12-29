module m114_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t114(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][7:0] ia, ib, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3);
  logic [4:0][7:0] x1;
  logic [3:0][39:0] m2;
  logic [1:0] wa3;
  logic [1:0] ra4;
  logic [4:0][7:0] x5;
  logic [4:0][7:0] x6;
  logic [4:0][7:0] x7;
  for (genvar i=0;i<5;i++) begin : gx1 m114_1 #(.D(3), .T(logic signed [7:0])) u (.clk, .en(v), .d(ia[i]), .k(ib[4-i]), .q(x1[i])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa3 <= '0; ra4 <= '0; end else begin if (v) begin wa3 <= wa3 + 1'b1; end if (c[0]) begin ra4 <= ra4 + 1'b1; end end
  always_ff @(posedge clk) if (v) m2[wa3] <= x1 ^ x1;
  always_ff @(posedge clk) x5 <= m2[ra4];
  for (genvar i=0;i<5;i++) always_comb begin x6[i] = 8'($countones(ib[i])) + x5[i]; if ((c[0] & ~c[3])) x6[i] = 8'((9'(ib[i]) + 9'(x5[i])) >> 1); else if ((c > 4'd9)) x6[i] = x6[i] ^ x5[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x7 <= '0; end else begin for (int i=0;i<5;i++) if (be[i]) x7[i] <= x1[i]; end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x7;
endmodule
