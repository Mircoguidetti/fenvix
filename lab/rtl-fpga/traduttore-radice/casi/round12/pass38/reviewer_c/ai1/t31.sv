module m31_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st assign s[j+1] = s[j] + d; end assign q = s[D];
endmodule
module t31(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][3:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3);
  logic [3:0][3:0] x1;
  logic [3:0][3:0] x2;
  logic [3:0][3:0] x3;
  logic [3:0][3:0] x4;
  logic [3:0][3:0] x5;
  logic [3:0][3:0] x6;
  m31_1 #(.W(4), .D(3)) ux1 [3:0] (.clk(clk), .en(be), .d(ia), .k(ib), .q(x1));
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x3 <= '0; end else begin if (c[1]) begin x3 <= x1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x5 <= '0; end else begin for (int i=0;i<4;i++) if (be[i]) x5[i] <= ib[i]; end
  for (genvar i=0;i<4;i++) begin : gx6 assign x6[i] = c[1] ? ^x1[i] ? x3[i] : ~x1[i] : ((c > 4'd9) ? 4'($signed(x1[i]) >>> x3[i][1:0]) : 4'((5'(x1[i]) + 5'(x3[i])) >> 1)); end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x5;
  assign o3 = x6;
endmodule
