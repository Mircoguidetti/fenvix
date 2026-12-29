module m1026_4 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1026(input logic clk, rst_n, v, input logic [3:0] c, input logic [6:0] be, input logic [6:0][2:0] ia, ib, output logic [20:0] o0, output logic [20:0] o1, output logic [20:0] o2, output logic [20:0] o3, output logic [20:0] o4);
  logic [6:0][2:0] x1;
  logic [6:0][2:0] x2;
  logic [6:0][2:0] x3;
  logic [6:0][2:0] x4;
  logic [6:0][2:0] x5;
  always_ff @(posedge clk) if (!rst_n) begin x1 <= '0; end else begin if (v) begin for (int i=0;i<7;i++) if (be[i]) x1[i] <= ib[i]; end end
  function automatic logic [1:0] lz2(input logic [2:0] x); logic [1:0] r; r = '0; for (int i=2;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<7;i++) begin : gx2 logic [1:0] n; assign n = lz2(x1[i]); always_comb begin x2[i] = x1[i] << n; x2[i][1:0] = x2[i][1:0] ^ n[1:0]; end end
  for (genvar i=0;i<7;i++) begin : gx3 assign x3[i] = c[0] ? $signed(ia[i]) < 0 ? -ia[i] : ia[i] : (c[0] ? 3'(6'($signed(ia[i])) * 6'($signed(x1[i])) >>> 1) : ^ia[i] ? x1[i] : ~ia[i]); end
  m1026_4 #(.W(3), .D(3)) ux4 [6:0] (.clk(clk), .en(be), .d(x3), .k(x1), .q(x4));
  always_ff @(posedge clk) if (!rst_n) begin x5 <= '0; end else begin if (v) begin for (int i=0;i<7;i++) if (be[i]) x5[i] <= x2[i]; end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x5;
endmodule
