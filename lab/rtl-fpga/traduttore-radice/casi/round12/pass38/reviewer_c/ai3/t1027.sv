module m1027_9 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1027(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][2:0] ia, ib, output logic [5:0] o0, output logic [5:0] o1, output logic [5:0] o2, output logic [5:0] o3, output logic [5:0] o4, output logic [5:0] o5);
  logic [1:0][2:0] x1;
  logic [1:0][2:0] x2;
  logic [1:0][2:0] x3;
  logic [1:0][2:0] x4;
  logic [1:0][2:0] x5;
  logic [1:0][2:0] x6;
  logic gck7;
  logic lat8;
  logic [1:0][2:0] x9;
  logic [1:0][2:0] x10;
  for (genvar i=0;i<2;i++) begin : gx1 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x1[i] <= 3'(i); end else begin if (be[i]) begin x1[i] <= ia[i] + 3'(i); end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin for (int i=0;i<2;i++) if (be[i]) x3[i] <= x1[i]; end
  function automatic logic [1:0] lz4(input logic [2:0] x); logic [1:0] r; r = '0; for (int i=2;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx4 logic [1:0] n; assign n = lz4(x3[i]); always_comb begin x4[i] = x3[i] << n; x4[i][1:0] = x4[i][1:0] ^ n[1:0]; end end
  always_latch if (!clk) lat8 = v & (c[0] & ~c[3]) | c[3];
  assign gck7 = clk & lat8;
  always_ff @(posedge gck7 or negedge rst_n) if (!rst_n) begin x6 <= '0; end else begin x6 <= x1; end
  for (genvar i=0;i<2;i++) begin : gx9 m1027_9 #(.D(3), .T(logic [2:0])) u (.clk, .en(v), .d(x3[i]), .k(x3[1-i]), .q(x9[i])); end
  for (genvar i=0;i<2;i++) always_comb begin x10[i] = (x6[i] == ib[i]) ? '1 : x6[i] ^ ib[i]; if ((c[0] & ~c[3])) x10[i] = x6[i] < 0 ? -x6[i] : x6[i]; else if (c[1]) x10[i] = x10[i] ^ ib[i]; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x6;
  assign o4 = x9;
  assign o5 = x10;
endmodule
