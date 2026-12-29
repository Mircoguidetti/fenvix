module m110_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m110_2 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module m110_5 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t110(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][11:0] ia, ib, output logic [59:0] o0, output logic [59:0] o1, output logic [59:0] o2, output logic [59:0] o3, output logic [59:0] o4);
  logic [4:0][11:0] x1;
  logic [4:0][11:0] x2;
  logic [4:0][11:0] x3;
  logic [4:0][11:0] x4;
  logic [4:0][11:0] x5;
  m110_1 #(.W(12), .D(1)) ux1 [4:0] (.clk(clk), .en(be), .d(ia), .k(ib), .q(x1));
  m110_2 #(.W(12), .D(2)) ux2 [4:0] (.clk(clk), .en(be), .d(ia), .k(ib), .q(x2));
  function automatic logic [3:0] lz3(input logic [11:0] x); logic [3:0] r; r = '0; for (int i=11;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx3 logic [3:0] n; assign n = lz3(ib[i]); always_comb begin x3[i] = ib[i] << n; x3[i][3:0] = x3[i][3:0] ^ n[3:0]; end end
  function automatic logic [3:0] lz4(input logic [11:0] x); logic [3:0] r; r = 4'd12; for (int i=0;i<12;i++) if (x[i]) r = 4'(11-i); return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx4 logic [3:0] n; assign n = lz4(x3[i]); always_comb begin x4[i] = x3[i] << n; x4[i][3:0] = x4[i][3:0] ^ n[3:0]; end end
  for (genvar i=0;i<5;i++) begin : gx5 m110_5 #(.D(1), .T(logic signed [11:0])) u (.clk, .en(v), .d(x4[i]), .k(ia[4-i]), .q(x5[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x5;
endmodule
