module m154_7 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t154(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [3:0][7:0] x3;
  logic [3:0][7:0] x4;
  logic [3:0][7:0] x5;
  logic [3:0][7:0] x6;
  logic [3:0][7:0] x7;
  function automatic logic [3:0] lz1(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx1 logic [3:0] n; assign n = lz1(ia[i]); always_comb begin x1[i] = ia[i] << n; x1[i][3:0] = x1[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk) if (!rst_n) begin x2 <= '0; end else begin for (int i=0;i<4;i++) if (be[i]) x2[i] <= ia[i]; end
  always_ff @(posedge clk) if (!rst_n) begin x4 <= '0; end else begin for (int i=0;i<4;i++) if (be[i]) x4[i] <= x2[i]; end
  assign x5 = {x2[0], x2[3:1]};
  always_ff @(posedge clk) if (!rst_n) begin x6 <= '0; end else begin if (v) begin x6 <= ib; end end
  for (genvar i=0;i<4;i++) begin : gx7 m154_7 #(.D(1), .T(logic signed [7:0])) u (.clk, .en(v), .d(ib[i]), .k(x5[3-i]), .q(x7[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x4;
  assign o3 = x5;
  assign o4 = x6;
  assign o5 = x7;
endmodule
