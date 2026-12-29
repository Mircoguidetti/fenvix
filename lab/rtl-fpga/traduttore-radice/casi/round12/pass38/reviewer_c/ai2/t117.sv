module m117_4 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m117_5 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t117(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3);
  logic [2:0][7:0] x1;
  logic [2:0][7:0] x2;
  logic [2:0][7:0] x3;
  logic [2:0][7:0] x4;
  logic [2:0][7:0] x5;
  function automatic logic [3:0] lz1(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx1 logic [3:0] n; assign n = lz1(ib[i]); always_comb begin x1[i] = ib[i] << n; x1[i][3:0] = x1[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin if (v) begin for (int i=0;i<3;i++) if (be[i]) x3[i] <= ib[i]; end end
  for (genvar i=0;i<3;i++) begin : gx4 m117_4 #(.D(1), .T(logic signed [7:0])) u (.clk, .en(v), .d(ib[i]), .k(x1[2-i]), .q(x4[i])); end
  for (genvar i=0;i<3;i++) begin : gx5 m117_5 #(.D(3), .T(logic signed [7:0])) u (.clk, .en(v), .d(x3[i]), .k(x3[2-i]), .q(x5[i])); end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x5;
endmodule
