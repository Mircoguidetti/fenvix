module m130_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t130(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3, output logic [63:0] o4, output logic [63:0] o5);
  logic [3:0][15:0] x1;
  logic [3:0][15:0] x2;
  logic [3:0][15:0] x3;
  logic [3:0][15:0] x4;
  logic [34:0] s5;
  logic [3:0][15:0] x6;
  logic [38:0] acc7;
  logic [38:0] r8;
  logic [3:0][15:0] x9;
  for (genvar i=0;i<4;i++) begin : gx1 m130_1 #(.D(1), .T(logic signed [15:0])) u (.clk, .en(v), .d(ib[i]), .k(ia[3-i]), .q(x1[i])); end
  function automatic logic [4:0] lz2(input logic [15:0] x); logic [4:0] r; r = '0; for (int i=15;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx2 logic [4:0] n; assign n = lz2(x1[i]); always_comb begin x2[i] = x1[i] << n; x2[i][4:0] = x2[i][4:0] ^ n[4:0]; end end
  function automatic logic [4:0] lz3(input logic [15:0] x); logic [4:0] r; r = '0; for (int i=15;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx3 logic [4:0] n; assign n = lz3(x1[i]); always_comb begin x3[i] = x1[i] << n; x3[i][4:0] = x3[i][4:0] ^ n[4:0]; end end
  always_ff @(posedge clk) if (!rst_n) begin x4 <= '0; end else begin if (v) begin x4 <= x1; end end
  always_comb begin s5 = '0; for (int i=0;i<4;i++) s5 = s5 + x2[i] * x3[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc7 <= '0; end else begin acc7 <= (c[0] & ~c[3]) ? 39'(s5) : acc7 + s5; end
  assign r8 = (acc7 + 39'd1) >> 1;
  always_comb for (int i=0;i<4;i++) if (r8 > 39'd65535) x6[i] = 16'(39'd65535); else x6[i] = 16'(r8) ^ x2[i];
  function automatic logic [4:0] lz9(input logic [15:0] x); logic [4:0] r; r = '0; for (int i=15;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx9 logic [4:0] n; assign n = lz9(x4[i]); always_comb begin x9[i] = x4[i] << n; x9[i][4:0] = x9[i][4:0] ^ n[4:0]; end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x6;
  assign o5 = x9;
endmodule
