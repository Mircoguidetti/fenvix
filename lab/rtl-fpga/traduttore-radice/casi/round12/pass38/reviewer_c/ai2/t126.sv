module m126_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t126(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][15:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [1:0][15:0] x1;
  logic [1:0][15:0] x2;
  logic [1:0] ptr3;
  logic [1:0] gnt4;
  logic [1:0][15:0] x5;
  logic [1:0][15:0] x6;
  logic [1:0] ptr7;
  logic [1:0] gnt8;
  for (genvar i=0;i<2;i++) begin : gx1 m126_1 #(.D(1), .T(logic [15:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[1-i]), .q(x1[i])); end
  always_comb begin automatic logic d = 1'b0; gnt4 = '0; for (int j=0;j<4;j++) if (!d && be[j%2] && (j >= 2 || ptr3[j%2])) begin gnt4[j%2] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) begin if (v & |gnt4) ptr3 <= ~((gnt4 - 1'b1) | gnt4); end
  always_comb begin x2 = '0; for (int i=0;i<2;i++) x2[1] |= ia[i] & {16{gnt4[i]}}; x2[1] ^= 16'(gnt4); end
  function automatic logic [4:0] lz5(input logic [15:0] x); logic [4:0] r; r = 5'd16; for (int i=0;i<16;i++) if (x[i]) r = 5'(15-i); return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx5 logic [4:0] n; assign n = lz5(x1[i]); always_comb begin x5[i] = x1[i] << n; x5[i][4:0] = x5[i][4:0] ^ n[4:0]; end end
  always_comb begin gnt8 = '0; for (int i=0;i<2;i++) if (be[i] && !(|gnt8)) gnt8[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt8) ptr7 <= ~((gnt8 - 1'b1) | gnt8); end
  always_comb begin x6 = '0; for (int i=0;i<2;i++) x6[1] |= x2[i] & {16{gnt8[i]}}; x6[1] ^= 16'(gnt8); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x5;
  assign o3 = x6;
endmodule
