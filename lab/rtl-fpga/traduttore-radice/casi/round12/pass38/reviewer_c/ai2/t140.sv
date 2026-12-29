module m140_1 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t140(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][3:0] ia, ib, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2);
  logic [1:0][3:0] x1;
  logic [1:0][3:0] x2;
  logic [1:0][3:0] x3;
  m140_1 #(.W(4), .D(3)) ux1 [1:0] (.clk(clk), .en(be), .d(ib), .k(ia), .q(x1));
  for (genvar i=0;i<2;i++) always_comb begin x2[i] = (ib[i] == ib[i]) ? '1 : ib[i] ^ ib[i]; if ((|c[3:1])) x2[i] = ib[i][3] ^ ib[i][0] ? {ib[i][2:0], ib[i][3]} : ib[i]; else if ((|c[3:1])) x2[i] = x2[i] ^ ib[i]; end
  assign x3 = {ia[0], ia[1:1]};
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
endmodule
