module m3_8 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t3(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][7:0] ia, ib, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2, output logic [39:0] o3, output logic [39:0] o4, output logic [39:0] o5, output logic [39:0] o6);
  logic [4:0][7:0] x1;
  logic [4:0] ptr2;
  logic [4:0] gnt3;
  logic [4:0][7:0] x4;
  logic [4:0][7:0] x5;
  logic [4:0][7:0] x6;
  logic [4:0][7:0] x7;
  logic [4:0][7:0] x8;
  logic [4:0][7:0] x9;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<5;i++) x1[4] |= ia[i] & {8{gnt3[i]}}; x1[1] ^= 8'(gnt3); end
  always_ff @(posedge clk) begin if (v) begin x4 <= ib; end end
  function automatic logic [3:0] lz5(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx5 logic [3:0] n; assign n = lz5(x4[i]); always_comb begin x5[i] = x4[i] << n; x5[i][3:0] = x5[i][3:0] ^ n[3:0]; end end
  assign x6 = 40'({x5,ia} >> (ia[0][2:0] * 8));
  function automatic logic [3:0] lz7(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<5;i++) begin : gx7 logic [3:0] n; assign n = lz7(x4[i]); always_comb begin x7[i] = x4[i] << n; x7[i][3:0] = x7[i][3:0] ^ n[3:0]; end end
  for (genvar i=0;i<5;i++) begin : gx8 m3_8 #(.D(2), .T(logic [7:0])) u (.clk, .en(v), .d(x6[i]), .k(x7[4-i]), .q(x8[i])); end
  always_ff @(posedge clk) begin if (v) begin for (int i=0;i<5;i++) if (be[i]) x9[i] <= x5[i]; end end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x6;
  assign o4 = x7;
  assign o5 = x8;
  assign o6 = x9;
endmodule
