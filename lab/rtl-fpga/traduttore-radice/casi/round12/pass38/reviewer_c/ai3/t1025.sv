module m1025_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t1025(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][8:0] ia, ib, output logic [17:0] o0, output logic [17:0] o1, output logic [17:0] o2, output logic [17:0] o3);
  logic [1:0][8:0] x1;
  logic [1:0][8:0] x2;
  logic [1:0][8:0] x3;
  logic [1:0][8:0] x4;
  logic gck5;
  logic lat6;
  logic [1:0][8:0] x7;
  for (genvar i=0;i<2;i++) begin : gx1 m1025_1 #(.D(2), .T(logic signed [8:0])) u (.clk, .en(v), .d(ib[i]), .k(ib[1-i]), .q(x1[i])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin if ((|c[3:1])) begin x3 <= x1; end end
  always_latch if (!clk) lat6 = v & (c > 4'd9) | c[3];
  assign gck5 = clk & lat6;
  always_ff @(posedge gck5 or negedge rst_n) if (!rst_n) begin x4 <= '0; end else begin x4 <= ib; end
  for (genvar i=0;i<2;i++) always_comb begin x7[i] = x3[i] - x1[i]; if (c[2]) x7[i] = 9'($signed(x3[i]) >>> x1[i][3:0]); else if ((c > 4'd9)) x7[i] = x7[i] ^ x1[i]; end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x7;
endmodule
