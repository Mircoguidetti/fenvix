module m115_2 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module m115_9 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t115(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2, output logic [23:0] o3, output logic [23:0] o4);
  logic [2:0][7:0] x1;
  logic [2:0][7:0] x2;
  logic [2:0][7:0] x3;
  logic signed [18:0] s4;
  logic [2:0][7:0] x5;
  logic signed [18:0] t6 [0:4];
  logic signed [22:0] acc7;
  logic signed [22:0] r8;
  logic [2:0][7:0] x9;
  function automatic logic [3:0] lz1(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx1 logic [3:0] n; assign n = lz1(ia[i]); always_comb begin x1[i] = ia[i] << n; x1[i][3:0] = x1[i][3:0] ^ n[3:0]; end end
  m115_2 #(.W(8), .D(3)) ux2 [2:0] (.clk(clk), .en(be), .d(x1), .k(x1), .q(x2));
  for (genvar i=0;i<3;i++) begin : gx3 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3[i] <= 8'(i); end else begin if (be[i]) begin x3[i] <= x2[i] + 8'(i); end end end
  for (genvar i=0;i<3;i++) assign t6[2+i] = $signed(x3[i]) * $signed(ia[i]);
  for (genvar i=0;i<2;i++) assign t6[i] = t6[2*i+1] + t6[2*i+2];
  assign s4 = t6[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc7 <= '0; end else begin acc7 <= (|c[3:1]) ? 23'(s4) : acc7 + s4; end
  assign r8 = (acc7 + 23'sd2) >>> 2;
  always_comb for (int i=0;i<3;i++) if (r8 > 23'sd127) x5[i] = 8'(23'sd127); else if (r8 < -23'sd128) x5[i] = {1'b1,{7{1'b0}}}; else x5[i] = 8'(r8) ^ x3[i];
  for (genvar i=0;i<3;i++) begin : gx9 m115_9 #(.D(3), .T(logic signed [7:0])) u (.clk, .en(v), .d(x2[i]), .k(x2[2-i]), .q(x9[i])); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x5;
  assign o4 = x9;
endmodule
