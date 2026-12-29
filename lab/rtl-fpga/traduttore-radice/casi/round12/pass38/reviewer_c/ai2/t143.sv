module m143_3 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t143(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][7:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3);
  logic [1:0][7:0] x1;
  logic [1:0][7:0] x2;
  logic [1:0][7:0] x3;
  logic [1:0][7:0] x4;
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x1[i] = 8'((9'(ib[i]) + 9'(ib[i])) >> 1); 2'd1: x1[i] = 8'($countones(ib[i])) + ib[i]; 2'd2: x1[i] = ib[i] << ib[i][2:0]; default: x1[i] = ib[i] - ib[i]; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x2 <= '0; end else begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x2[i] <= ib[i]; end end
  for (genvar i=0;i<2;i++) begin : gx3 m143_3 #(.D(2), .T(logic signed [7:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[1-i]), .q(x3[i])); end
  always_comb for (int i=0;i<2;i++) x4[i] = ib[(i + x2[0][0:0]) % 2];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
endmodule
